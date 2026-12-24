import 'package:flutter/services.dart';

part 'device_id_unavailable.dart';
part 'android_device_id.dart';

/// The phone's own device ID, which the backend uses to keep each collector
/// to one registered phone (owner decision 2026-11-23, D36): sent as
/// `deviceId` at collector sign-in and with every refresh.
///
/// It's read once, at sign-in, and saved with the session, so the
/// background sync (which runs without the app's screens) can refresh too.
abstract interface class DeviceIdSource {
  /// Throws [DeviceIdUnavailable] when the phone doesn't give one.
  Future<String> read();

  /// The phone's maker and model, e.g. "samsung SM-A155F", sent when the
  /// phone is set up so Bynex Labs staff can tell devices apart (Ben, 23 Dec
  /// 2026). Throws [DeviceIdUnavailable] when the phone doesn't give one.
  Future<String> readName();
}
