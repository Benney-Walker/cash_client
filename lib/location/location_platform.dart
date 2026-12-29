import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

part 'location_access.dart';
part 'location_fix.dart';
part 'device_location_platform.dart';

/// The phone's location and battery, behind an interface so tests can
/// script them.
abstract interface class LocationPlatform {
  Future<LocationAccess> access();

  /// Shows Android's location prompt if it still can, then reports the
  /// result.
  Future<LocationAccess> requestAccess();

  /// Readings about every [interval], kept going while the app is in the
  /// background by a foreground service with a notification that stays
  /// showing (owner decision 2026-11-24). Cancelling the subscription stops
  /// the service and removes the notification.
  Stream<LocationFix> trackEvery(Duration interval);

  /// A fresh reading, or an error if none comes within [timeLimit].
  Future<LocationFix> currentFix(Duration timeLimit);

  /// The position the phone last had, with when it was taken, at once and
  /// without a new reading; null if it has none.
  Future<LocationFix?> lastKnownFix();

  /// True when location is turned on, false when off.
  Stream<bool> serviceChanges();

  Future<int?> batteryPercent();

  Future<void> openAppSettings();

  Future<void> openLocationSettings();
}
