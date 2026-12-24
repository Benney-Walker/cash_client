import 'package:flutter/foundation.dart';

/// The short-lived token from `/device-registrations`. Kept in memory only
/// (Part C.1.1). It lasts about 10 minutes; the company backend refuses an
/// expired one with a 401, and the phone registers again.
@immutable
class DeviceRegistration {
  const DeviceRegistration({required this.token});

  final String token;
}
