/// Structured application error hierarchy with user-facing messages.
sealed class AppException implements Exception {
  const AppException(this.message, {this.code, this.cause});

  final String message;
  final String? code;
  final Object? cause;

  @override
  String toString() => 'AppException($code): $message';
}

class AuthAppException extends AppException {
  const AuthAppException(super.message, {super.code, super.cause});
}

class NetworkAppException extends AppException {
  const NetworkAppException(super.message, {super.code, super.cause});
}

class StorageAppException extends AppException {
  const StorageAppException(super.message, {super.code, super.cause});
}

class ConfigAppException extends AppException {
  const ConfigAppException(super.message, {super.code, super.cause});
}
