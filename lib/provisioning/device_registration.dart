import 'package:flutter/foundation.dart';

/// The short-lived token from `devices/register`. Kept in memory only (API
/// spec section 2).
@immutable
class DeviceRegistration {
  const DeviceRegistration({required this.token, required this.expiresAt});

  /// Treated as expired this much early, so it doesn't run out in flight.
  static const _safetyMargin = Duration(seconds: 30);

  final String token;
  final DateTime expiresAt;

  bool isUsableAt(DateTime now) =>
      now.isBefore(expiresAt.subtract(_safetyMargin));
}
