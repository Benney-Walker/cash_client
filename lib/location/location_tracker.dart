import 'dart:async';

import 'package:flutter/widgets.dart';

import 'location_platform.dart';
import 'location_point.dart';
import 'location_store.dart';

part 'location_unavailable.dart';

/// Location tracking for the collector (owner decisions 2026-11-23 and
/// 2026-11-24, D34):
///
/// - a point every 5 minutes while the collector is signed in and their day
///   isn't submitted, even with the app closed (a foreground service shows
///   a notification while it runs);
/// - a point with each payment, carrying the payment's key
///   ([paymentPoint]);
/// - points are kept on the phone and sent before payments
///   (`LocationSync`), because the backend refuses a payment without a
///   point within 15 minutes of it;
/// - no recording while location is off or not allowed (owner decision
///   2026-11-24): there'd be no point, so the backend would refuse it.
///
/// The app tells it when tracking is wanted ([track]); it runs whenever
/// that's so and location is [isReady].
class LocationTracker extends ChangeNotifier with WidgetsBindingObserver {
  LocationTracker({
    required this._platform,
    required this._store,
    required this._staffId,
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now;

  final LocationPlatform _platform;
  final LocationStore _store;
  final String? Function() _staffId;
  final DateTime Function() _now;

  /// How often the regular point is taken.
  static const every = Duration(minutes: 5);

  /// Android may deliver readings early (when another app asks for its
  /// location); closer than this to the last point, a reading is skipped.
  static const minGap = Duration(minutes: 4, seconds: 30);

  /// How long a payment waits for a fresh reading.
  static const fixTimeLimit = Duration(seconds: 20);

  /// A regular point this accurate is kept as it comes. Android often hands
  /// the 5-minute reading over from the cell tower (500 m and worse: 39 of
  /// the first 59 points were over 100 m, 28–29 Dec 2026), so a worse one
  /// asks for a fresh GPS reading first, as payments do (Ben, 30 Dec 2026).
  static const goodEnoughMeters = 30.0;

  /// How long a regular point waits for a reading within
  /// [goodEnoughMeters] before the best one it got is kept anyway (Ben:
  /// a poor point is still sent, so the trail has no gap).
  static const improveFor = Duration(seconds: 30);

  /// At most this many fresh readings per point: a phone indoors answers
  /// each one quickly with the same poor fix.
  static const maxImproveTries = 3;

  /// A point this recent covers a payment without waiting for a fresh
  /// reading (owner decision 2026-11-24: 10 minutes; Ben cut it to 5 on
  /// 28 Dec 2026). Well inside the backend's 15 minutes.
  static const recentEnough = Duration(minutes: 5);

  /// Runs after each regular point is saved, so it can be sent straight
  /// away. Set by the app once the sync exists.
  VoidCallback? onPoint;

  LocationAccess _access = LocationAccess.denied;
  bool _checked = false;
  bool _wanted = false;
  bool _watching = false;
  StreamSubscription<LocationFix>? _tracking;
  DateTime? _trackingSince;
  StreamSubscription<bool>? _service;
  DateTime? _lastTracked;

  LocationAccess get access => _access;

  /// Location is allowed and turned on.
  bool get isReady => _access == LocationAccess.ready;

  /// Location is known to be off or not allowed, so payments can't be
  /// recorded. False until the first check, so home doesn't flash "Turn on
  /// location" before it.
  bool get isOff => _checked && !isReady;

  /// The collector hasn't allowed location (or said no for good). False
  /// until the first check, so nothing flashes up before it.
  bool get needsPermission =>
      _checked &&
      (_access == LocationAccess.denied ||
          _access == LocationAccess.deniedForever);

  bool get isTracking => _tracking != null;

  /// Starts following the app's lifecycle and the phone's location switch,
  /// so [access] stays current when the collector comes back from Settings.
  void startWatching() {
    if (_watching) {
      return;
    }
    _watching = true;
    WidgetsBinding.instance.addObserver(this);
    try {
      _service = _platform.serviceChanges().listen(
            (_) => checkAccess(),
            onError: (Object _) {},
          );
    } catch (_) {
      // Resuming the app still re-checks.
    }
  }

  void stopWatching() {
    if (!_watching) {
      return;
    }
    _watching = false;
    WidgetsBinding.instance.removeObserver(this);
    _service?.cancel();
    _service = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _recheckOnResume();
    }
  }

  Future<LocationAccess> checkAccess() async {
    try {
      _setAccess(await _platform.access());
    } catch (_) {
      // Keep what we knew.
    }
    return _access;
  }

  /// Shows Android's location prompt (the disclosure screen's "Turn on
  /// location").
  Future<LocationAccess> requestAccess() async {
    try {
      _setAccess(await _platform.requestAccess());
    } catch (_) {
      await checkAccess();
    }
    return _access;
  }

  /// Does what it takes to get location working: Android's prompt if it can
  /// still ask, otherwise the app's settings, or the phone's location
  /// switch when it's only turned off.
  Future<void> fixAccess() async {
    final access = await checkAccess();
    try {
      switch (access) {
        case LocationAccess.ready:
          return;
        case LocationAccess.denied:
          await requestAccess();
        case LocationAccess.deniedForever:
          await _platform.openAppSettings();
        case LocationAccess.serviceOff:
          await _platform.openLocationSettings();
      }
    } catch (_) {
      // Nothing more the app can do; the button stays.
    }
  }

  /// Whether the app wants tracking: a collector is signed in and their day
  /// isn't submitted. Safe to call as often as that might have changed.
  void track(bool wanted) {
    _wanted = wanted;
    _apply();
  }

  /// Covers a payment with a location point, before it's saved, under the
  /// payment's idempotency key.
  ///
  /// With a point from the last [recentEnough] (tracking takes one every
  /// [every]), the payment needn't wait: this returns at once and the fresh
  /// reading follows in the background (Ben, 28 Dec 2026: saving was slow
  /// while it waited up to [fixTimeLimit] for a reading). Without one, it
  /// waits for the reading.
  ///
  /// Throws [LocationUnavailable] when location is off or not allowed, or
  /// when there's no recent point and no reading comes: the backend would
  /// refuse that payment, so it isn't saved.
  Future<void> paymentPoint(String paymentKey) async {
    final staffId = _staffId();
    if (staffId == null) {
      return;
    }
    if (!isReady && await checkAccess() != LocationAccess.ready) {
      throw LocationUnavailable.off;
    }

    final paidAt = _now();
    if (await _hasRecentPoint(staffId)) {
      unawaited(_savePaymentPointLater(staffId, paymentKey, paidAt));
      return;
    }
    final fix = await _freshFix() ?? await _recentLastKnown(paidAt);
    if (fix == null) {
      throw LocationUnavailable.noFix;
    }
    await _save(staffId, fix, LocationTrigger.payment, paymentKey);
  }

  /// Whether a position taken [at] covers a payment at [now].
  static bool _isRecent(DateTime at, DateTime now) =>
      now.difference(at) <= recentEnough &&
      !at.isAfter(now.add(const Duration(minutes: 1)));

  /// A point from the last [recentEnough], which covers a payment now.
  Future<bool> _hasRecentPoint(String staffId) async {
    final DateTime? latest;
    try {
      latest = await _store.latestRecordedAt(staffId);
    } catch (error) {
      debugPrint('Latest location point not read: $error');
      return false;
    }
    return latest != null && _isRecent(latest, _now());
  }

  /// The phone's last known position, if it was taken within
  /// [recentEnough] of [paidAt].
  Future<LocationFix?> _recentLastKnown(DateTime paidAt) async {
    try {
      final known = await _platform.lastKnownFix();
      final takenAt = known?.takenAt;
      return takenAt != null && _isRecent(takenAt, paidAt) ? known : null;
    } catch (error) {
      debugPrint('No last known position: $error');
      return null;
    }
  }

  /// A fresh reading, or null when none comes in time (indoors, say).
  Future<LocationFix?> _freshFix() async {
    try {
      return await _platform
          .currentFix(fixTimeLimit)
          .timeout(fixTimeLimit + const Duration(seconds: 5));
    } catch (error) {
      debugPrint('No location reading: $error');
      return null;
    }
  }

  /// The payment is already saved and covered by a recent point. Its own
  /// point, the only kind the backend gets (Ben, 30 Dec 2026), comes from a
  /// fresh reading; without one (indoors, say), from the most recent point
  /// on the phone, as the collector's last 5-minute point usually is; and
  /// failing that, the phone's last known position. An unsaved one is only
  /// logged.
  Future<void> _savePaymentPointLater(
    String staffId,
    String paymentKey,
    DateTime paidAt,
  ) async {
    try {
      final fresh = await _freshFix();
      if (fresh != null) {
        await _save(staffId, fresh, LocationTrigger.payment, paymentKey);
        return;
      }
      final tracked = await _store.latest(staffId);
      if (tracked == null || !_isRecent(tracked.recordedAt, paidAt)) {
        final known = await _recentLastKnown(paidAt);
        if (known != null) {
          await _save(staffId, known, LocationTrigger.payment, paymentKey);
        }
        return;
      }
      await _store.add(
        staffId,
        LocationPoint(
          latitude: tracked.latitude,
          longitude: tracked.longitude,
          accuracyMeters: tracked.accuracyMeters,
          batteryPercent: tracked.batteryPercent,
          trigger: LocationTrigger.payment,
          paymentKey: paymentKey,
          // When it was taken, which the backend checks against the
          // payment's time.
          recordedAt: tracked.recordedAt,
        ),
      );
    } catch (error) {
      debugPrint('Payment location point not saved: $error');
    }
  }

  void _setAccess(LocationAccess access) {
    final changed = !_checked || access != _access;
    _checked = true;
    _access = access;
    if (!changed) {
      return;
    }
    _apply();
    notifyListeners();
  }

  void _apply() {
    if (_wanted && isReady && _staffId() != null) {
      _startTracking();
    } else {
      _stopTracking();
    }
  }

  /// With no point for this long while tracking, the stream is taken to
  /// have stalled (Ben's phone, 28 Dec 2026: 2 points in 2½ hours).
  static const stalledAfter = Duration(minutes: 15);

  /// Back in the app: location may have changed, and tracking that ended
  /// or stalled in the background starts again. Android only lets the
  /// location service start while the app is on screen, so this is where.
  Future<void> _recheckOnResume() async {
    await checkAccess();
    if (!_wanted || !isReady || _staffId() == null) {
      return;
    }
    if (_tracking == null) {
      _startTracking();
      return;
    }
    final since = _trackingSince;
    final lastPoint = _lastTracked;
    final now = _now();
    final stalled = since != null &&
        now.difference(since) >= stalledAfter &&
        (lastPoint == null || now.difference(lastPoint) >= stalledAfter);
    if (stalled) {
      debugPrint('Location tracking stalled; starting it again.');
      _stopTracking();
      _startTracking();
    }
  }

  void _startTracking() {
    if (_tracking != null) {
      return;
    }
    try {
      _trackingSince = _now();
      _tracking = _platform.trackEvery(every).listen(
            _onFix,
            // A passing error doesn't stop tracking: only location switched
            // off or permission taken away does, through the access check
            // (before 29 Dec 2026 any error stopped it for the day).
            onError: (Object error) {
              debugPrint('Location tracking error: $error');
              checkAccess();
            },
            // Ended by the phone: it starts again when the app comes back.
            onDone: () {
              debugPrint('Location tracking ended.');
              _tracking = null;
            },
          );
    } catch (error) {
      debugPrint('Location tracking not started: $error');
      _tracking = null;
    }
  }

  void _stopTracking() {
    final tracking = _tracking;
    _tracking = null;
    _trackingSince = null;
    tracking?.cancel();
  }

  Future<void> _onFix(LocationFix fix) async {
    final staffId = _staffId();
    if (staffId == null) {
      return;
    }
    final now = _now();
    final last = _lastTracked;
    if (last != null && now.difference(last).abs() < minGap) {
      return;
    }
    _lastTracked = now;
    final best = await _improved(fix);
    try {
      await _save(staffId, best, LocationTrigger.every5Min, null);
    } catch (_) {
      return;
    }
    onPoint?.call();
  }

  /// [start], or a more accurate fresh reading taken within [improveFor]
  /// when [start] is worse than [goodEnoughMeters].
  Future<LocationFix> _improved(LocationFix start) async {
    var best = start;
    final deadline = _now().add(improveFor);
    for (var tries = 0;
        tries < maxImproveTries && best.accuracyMeters > goodEnoughMeters;
        tries++) {
      final left = deadline.difference(_now());
      if (left <= Duration.zero) {
        break;
      }
      final LocationFix fresh;
      try {
        fresh = await _platform
            .currentFix(left)
            .timeout(left + const Duration(seconds: 5));
      } catch (_) {
        // No reading in time (indoors): the best so far is kept.
        break;
      }
      if (fresh.accuracyMeters < best.accuracyMeters) {
        best = fresh;
      }
    }
    return best;
  }

  Future<void> _save(
    String staffId,
    LocationFix fix,
    LocationTrigger trigger,
    String? paymentKey,
  ) async {
    int? battery;
    try {
      battery = await _platform.batteryPercent();
    } catch (_) {
      battery = null;
    }
    await _store.add(
      staffId,
      LocationPoint(
        latitude: fix.latitude,
        longitude: fix.longitude,
        accuracyMeters: fix.accuracyMeters,
        batteryPercent: battery,
        trigger: trigger,
        paymentKey: paymentKey,
        // The phone's clock, like the payment's createdAt it's checked
        // against; a remembered position keeps the time it was taken.
        recordedAt: fix.takenAt ?? _now().toUtc(),
      ),
    );
  }

  @override
  void dispose() {
    _stopTracking();
    stopWatching();
    super.dispose();
  }
}
