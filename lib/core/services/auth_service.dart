import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../errors/app_exception.dart';

/// Lightweight authenticated user identity independent of FirebaseAuth's User class
/// so repositories and tests remain clean and decoupled.
class AuthSessionUser {
  const AuthSessionUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.providerId = 'firebase',
  });

  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String providerId;
}

/// Abstract authentication service contract.
abstract class AuthService {
  bool get isFirebaseReady;
  AuthSessionUser? get currentUser;
  Stream<AuthSessionUser?> authStateChanges();

  Future<AuthSessionUser> signInWithGoogle();
  Future<AuthSessionUser> signInWithApple();
  Future<AuthSessionUser> signInWithEmail({
    required String email,
    required String password,
  });
  Future<AuthSessionUser> registerWithEmail({
    required String email,
    required String password,
  });
  Future<void> signOut();
  Future<void> deleteAccount();
}

/// Production Firebase Authentication service supporting Google, Apple, and Email/Password.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth}) : _auth = firebaseAuth;

  final FirebaseAuth? _auth;
  bool _googleInitialized = false;

  @override
  bool get isFirebaseReady => _auth != null || Firebase.apps.isNotEmpty;

  FirebaseAuth get _firebaseAuth {
    if (!isFirebaseReady) {
      throw const ConfigAppException(
        'Firebase is not configured yet. Add google-services.json / GoogleService-Info.plist or run `flutterfire configure` to enable live sign-in.',
        code: 'firebase-not-configured',
      );
    }
    return _auth ?? FirebaseAuth.instance;
  }

  AuthSessionUser? _mapUser(User? user) {
    if (user == null) return null;
    final provider = user.providerData.isNotEmpty
        ? user.providerData.first.providerId
        : 'firebase';
    return AuthSessionUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
      providerId: provider,
    );
  }

  @override
  AuthSessionUser? get currentUser {
    if (!isFirebaseReady) return null;
    return _mapUser(_firebaseAuth.currentUser);
  }

  @override
  Stream<AuthSessionUser?> authStateChanges() {
    if (!isFirebaseReady) {
      return Stream<AuthSessionUser?>.value(null);
    }
    return _firebaseAuth.authStateChanges().map(_mapUser);
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize();
    _googleInitialized = true;
  }

  @override
  Future<AuthSessionUser> signInWithGoogle() async {
    final auth = _firebaseAuth;
    try {
      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider()
          ..addScope('email')
          ..setCustomParameters({'prompt': 'select_account'});
        final credential = await auth.signInWithPopup(googleProvider);
        final mapped = _mapUser(credential.user);
        if (mapped == null) {
          throw const AuthAppException('Google sign-in returned no user.');
        }
        return mapped;
      }

      await _ensureGoogleInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthAppException(
          'Unable to retrieve Google ID token. Check OAuth client configuration.',
          code: 'missing-id-token',
        );
      }

      final authz = await account.authorizationClient.authorizationForScopes([
        'email',
        'profile',
      ]);

      final oauthCredential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: authz?.accessToken,
      );
      final userCred = await auth.signInWithCredential(oauthCredential);
      final mapped = _mapUser(userCred.user);
      if (mapped == null) {
        throw const AuthAppException('Google sign-in failed to create session.');
      }
      return mapped;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthAppException(
          'Google sign-in was cancelled.',
          code: 'cancelled',
        );
      }
      throw AuthAppException(
        e.description ?? 'Google sign-in failed.',
        code: e.code.name,
        cause: e,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    }
  }

  @override
  Future<AuthSessionUser> signInWithApple() async {
    final auth = _firebaseAuth;
    try {
      if (kIsWeb) {
        final appleProvider = AppleAuthProvider()
          ..addScope('email')
          ..addScope('name');
        final credential = await auth.signInWithPopup(appleProvider);
        final mapped = _mapUser(credential.user);
        if (mapped == null) {
          throw const AuthAppException('Apple sign-in returned no user.');
        }
        return mapped;
      }

      final rawNonce = _generateNonce();
      final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      final oauthCred = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
        accessToken: appleCredential.authorizationCode,
      );

      final userCred = await auth.signInWithCredential(oauthCred);
      final mapped = _mapUser(userCred.user);
      if (mapped == null) {
        throw const AuthAppException('Apple sign-in failed to create session.');
      }
      return mapped;
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw const AuthAppException(
          'Apple sign-in was cancelled.',
          code: 'cancelled',
        );
      }
      throw AuthAppException(
        e.message,
        code: e.code.name,
        cause: e,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    }
  }

  @override
  Future<AuthSessionUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _firebaseAuth;
    try {
      final cred = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final mapped = _mapUser(cred.user);
      if (mapped == null) {
        throw const AuthAppException('Email sign-in failed.');
      }
      return mapped;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    }
  }

  @override
  Future<AuthSessionUser> registerWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _firebaseAuth;
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final mapped = _mapUser(cred.user);
      if (mapped == null) {
        throw const AuthAppException('Account creation failed.');
      }
      return mapped;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    }
  }

  @override
  Future<void> signOut() async {
    if (!isFirebaseReady) return;
    try {
      if (!kIsWeb) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    await _firebaseAuth.signOut();
  }

  @override
  Future<void> deleteAccount() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthAppException('No active user session found.');
    }
    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        // Attempt provider reauthentication before deleting
        final providerId = user.providerData.isNotEmpty
            ? user.providerData.first.providerId
            : '';
        if (providerId == 'google.com') {
          await signInWithGoogle();
          await _firebaseAuth.currentUser?.delete();
          return;
        } else if (providerId == 'apple.com') {
          await signInWithApple();
          await _firebaseAuth.currentUser?.delete();
          return;
        }
        throw const AuthAppException(
          'Please sign out and sign back in to confirm account deletion.',
          code: 'requires-recent-login',
        );
      }
      throw _mapFirebaseAuthException(e);
    }
  }

  AuthAppException _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return const AuthAppException(
          'Network connection unavailable. Please check your internet and try again.',
          code: 'network-request-failed',
        );
      case 'account-exists-with-different-credential':
        return const AuthAppException(
          'An account already exists with the same email using a different sign-in method.',
          code: 'account-exists-with-different-credential',
        );
      case 'email-already-in-use':
        return const AuthAppException(
          'This email is already registered. Try signing in instead.',
          code: 'email-already-in-use',
        );
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthAppException(
          'Incorrect email or password. Please try again.',
          code: 'invalid-credential',
        );
      case 'user-not-found':
        return const AuthAppException(
          'No account found for that email address.',
          code: 'user-not-found',
        );
      case 'weak-password':
        return const AuthAppException(
          'Password must be at least 6 characters long.',
          code: 'weak-password',
        );
      default:
        return AuthAppException(
          e.message ?? 'Authentication error (${e.code}).',
          code: e.code,
          cause: e,
        );
    }
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }
}
