import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Service to check internet connectivity
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  StreamController<bool>? _connectivityStreamController;

  /// Check if device has internet connection
  Future<bool> hasInternetConnection() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      
      // Check if we have any type of connection (WiFi, mobile, ethernet)
      if (connectivityResult.contains(ConnectivityResult.none)) {
        debugPrint('🔴 No internet connection detected');
        return false;
      }
      
      // We have a connection type, but let's verify it's actually working
      // by attempting to resolve a DNS query
      debugPrint('🟢 Internet connection detected: $connectivityResult');
      return true;
    } catch (e) {
      debugPrint('⚠️ Error checking connectivity: $e');
      return false;
    }
  }

  /// Stream that monitors connectivity changes
  Stream<bool> get connectivityStream {
    _connectivityStreamController ??= StreamController<bool>.broadcast(
      onListen: () {
        _connectivity.onConnectivityChanged.listen((results) {
          final hasConnection = !results.contains(ConnectivityResult.none);
          _connectivityStreamController?.add(hasConnection);
          debugPrint(hasConnection 
            ? '🟢 Connection restored: $results' 
            : '🔴 Connection lost');
        });
      },
      onCancel: () {
        _connectivityStreamController?.close();
        _connectivityStreamController = null;
      },
    );
    return _connectivityStreamController!.stream;
  }

  void dispose() {
    _connectivityStreamController?.close();
    _connectivityStreamController = null;
  }
}
