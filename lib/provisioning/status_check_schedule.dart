import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

import 'provisioning_controller.dart';

/// When the app asks the company backend about its status (Ben, 5 December
/// 2026; company backend doc, Part 3.6): at start (the controller does
/// that), when the app comes back to the foreground, and every 30 minutes
/// (plus a random 0–5 minutes) while it's in the foreground. Releases are
/// known only to the company backend, so these checks catch one within
/// about 30 minutes. Failures wait for the next moment; nothing is shown.
class StatusCheckSchedule with WidgetsBindingObserver {
  StatusCheckSchedule(
    this._controller, {
    DateTime Function()? now,
    Random? random,
  })  : _now = now ?? DateTime.now,
        _random = random ?? Random();

  static const checkEvery = Duration(minutes: 30);

  /// So phones that start together don't all ask at once.
  static const maxOffset = Duration(minutes: 5);

  /// A check this soon after a successful one is skipped on resume.
  static const recentEnough = Duration(minutes: 5);

  final ProvisioningController _controller;
  final DateTime Function() _now;
  final Random _random;

  Timer? _timer;
  bool _running = false;

  /// Follows the app's lifecycle and starts the 30-minute timer.
  void start() {
    if (_running) {
      return;
    }
    _running = true;
    WidgetsBinding.instance.addObserver(this);
    _scheduleNext();
  }

  void stop() {
    if (!_running) {
      return;
    }
    _running = false;
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _timer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _checkOnResume();
        _scheduleNext();
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        // Only while in the foreground: the phone isn't woken for this.
        _timer?.cancel();
        _timer = null;
      case AppLifecycleState.inactive:
        break;
    }
  }

  void _checkOnResume() {
    final last = _controller.lastSuccessfulCheck;
    if (last != null && _now().difference(last) < recentEnough) {
      return;
    }
    _check();
  }

  void _scheduleNext() {
    _timer?.cancel();
    final offset = Duration(
      milliseconds: _random.nextInt(maxOffset.inMilliseconds + 1),
    );
    _timer = Timer(checkEvery + offset, () {
      _check();
      _scheduleNext();
    });
  }

  void _check() {
    _controller.checkStatus().catchError((Object error) {
      debugPrint('Scheduled status check failed: $error');
      return false;
    });
  }
}
