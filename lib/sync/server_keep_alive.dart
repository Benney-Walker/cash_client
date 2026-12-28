import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../api/endpoint.dart';

/// Calls the credit union's backend every [every] while a collector is
/// signed in, so a host that puts idle servers to sleep doesn't stop it
/// mid-day (Ben, 28 Dec 2026). Approval of the day ends the session, which
/// stops it.
///
/// It runs on the app's clock, so it keeps going with the app closed for as
/// long as location tracking keeps the app running. A failed call (no
/// connection, a timeout, an error answer) is skipped; the next one is
/// [every] later.
class ServerKeepAlive {
  ServerKeepAlive({required this._baseUrl, required this._client});

  final String _baseUrl;
  final http.Client _client;

  /// Under the 15 idle minutes after which hosts such as Render put a free
  /// server to sleep, with room for a late call.
  static const every = Duration(minutes: 8);

  /// Public on the backend: needs no sign-in, does no work.
  static const healthPath = '/actuator/health';

  static const callTimeLimit = Duration(seconds: 30);

  Timer? _timer;

  bool get isRunning => _timer != null;

  /// Starts the calls; the first comes [every] from now, since signing in
  /// has just reached the server.
  void start() {
    _timer ??= Timer.periodic(every, (_) => _call());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _call() async {
    try {
      await _client
          .get(apiUri(_baseUrl, healthPath))
          .timeout(callTimeLimit);
    } on Exception catch (error) {
      debugPrint('Keep-alive call skipped: $error');
    }
  }
}
