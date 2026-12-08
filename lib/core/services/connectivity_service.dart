import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Tracks network connectivity so SceneEcho can surface a subtle offline
/// indicator and flush queued favorite/profile syncs when online returns.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Future<bool> isOnline() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return !results.contains(ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  Stream<bool> onlineChanges() {
    return _connectivity.onConnectivityChanged.map(
      (results) => !results.contains(ConnectivityResult.none),
    );
  }
}
