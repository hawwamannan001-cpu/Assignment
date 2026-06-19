import 'package:connectivity_plus/connectivity_plus.dart';

/// Thin wrapper around connectivity_plus so the rest of the app doesn't
/// depend directly on the plugin. Used by the repository to decide whether
/// to hit the API or fall back to the local Hive cache.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  Future<bool> get isOnline async {
    final List<ConnectivityResult> result =
        await _connectivity.checkConnectivity();
    return result.any((r) => r != ConnectivityResult.none);
  }

  /// Stream of true/false whenever connectivity changes, so the UI/provider
  /// can react (e.g. auto re-sync when the device comes back online).
  Stream<bool> get onStatusChange => _connectivity.onConnectivityChanged.map(
        (results) => results.any((r) => r != ConnectivityResult.none),
      );
}
