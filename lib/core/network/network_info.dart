import 'package:connectivity_plus/connectivity_plus.dart';

/// MediBudget — Network Connectivity Checker
/// Provides reactive connectivity status for offline-first features
class NetworkInfo {
  final Connectivity _connectivity;

  NetworkInfo({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  /// Check if device is currently connected
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  /// Stream of connectivity changes
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged;

  /// Get current connectivity type description
  Future<String> get connectionType async {
    final result = await _connectivity.checkConnectivity();
    if (result.contains(ConnectivityResult.wifi)) return 'WiFi';
    if (result.contains(ConnectivityResult.mobile)) return 'Mobile Data';
    if (result.contains(ConnectivityResult.ethernet)) return 'Ethernet';
    return 'None';
  }
}
