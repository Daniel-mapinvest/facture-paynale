import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Service that monitors network connectivity status.
///
/// Provides a synchronous [isOnline] getter and a reactive
/// [onConnectivityChanged] stream.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  /// Cached last-known connectivity status.
  bool _isOnline = true;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  /// Whether the device currently has network access.
  bool get isOnline => _isOnline;

  /// Initializes the service and starts listening for connectivity changes.
  ///
  /// Call this once during app startup.
  Future<void> initialize() async {
    final results = await _connectivity.checkConnectivity();
    _isOnline = _hasConnection(results);
    _subscription = _connectivity.onConnectivityChanged.listen(_onChanged);
  }

  /// Stream that emits `true` when the device goes online and `false`
  /// when it goes offline.
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map(_hasConnection);
  }

  /// Performs a fresh connectivity check and updates the cached value.
  Future<bool> checkConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    _isOnline = _hasConnection(results);
    return _isOnline;
  }

  void _onChanged(List<ConnectivityResult> results) {
    _isOnline = _hasConnection(results);
  }

  bool _hasConnection(List<ConnectivityResult> results) {
    return results.any(
      (r) =>
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.ethernet,
    );
  }

  /// Cancels the connectivity listener. Call when the service is no longer needed.
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}
