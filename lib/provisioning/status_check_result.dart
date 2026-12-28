import 'package:flutter/foundation.dart';

import 'device_status.dart';

/// The answer to `POST /device-status-checks`.
@immutable
class StatusCheckResult {
  const StatusCheckResult({required this.status, this.updatedConfig});

  final DeviceStatus status;

  /// A new signed config, when the credit union's name or backend changed.
  final String? updatedConfig;
}
