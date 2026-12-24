import 'package:flutter/foundation.dart';

part 'location_trigger.dart';
part 'location_batch_result.dart';

/// One reading of where the phone was (owner decisions 2026-11-23, D34),
/// as it's kept on the phone and sent to `POST /api/v1/collectors/me/locations`.
@immutable
class LocationPoint {
  const LocationPoint({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    this.batteryPercent,
    required this.trigger,
    this.paymentKey,
    required this.recordedAt,
  }) : assert(
          (trigger == LocationTrigger.payment) == (paymentKey != null),
          'Only a PAYMENT point carries a payment key, and it always does',
        );

  /// The row's id on the phone; null until it's stored.
  final int? id;

  final double latitude;
  final double longitude;

  /// How far off the reading may be, in metres, as the phone reports it.
  final double accuracyMeters;

  /// 0–100, when the phone can tell.
  final int? batteryPercent;

  final LocationTrigger trigger;

  /// The payment's idempotency key, for a [LocationTrigger.payment] point.
  final String? paymentKey;

  /// The phone's clock when the reading arrived, in UTC. The backend
  /// compares it with the payment's `createdAt`, which comes from the same
  /// clock.
  final DateTime recordedAt;
}
