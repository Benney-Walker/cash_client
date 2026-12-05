part of 'location_point.dart';

/// Why a location point was taken (backend `LocationTrigger`).
enum LocationTrigger {
  /// The regular point, every 5 minutes while the collector is signed in.
  every5Min('EVERY_5_MIN'),

  /// Taken when a payment is recorded; carries the payment's key.
  payment('PAYMENT');

  const LocationTrigger(this.wireName);

  final String wireName;

  static LocationTrigger? fromWire(Object? value) {
    for (final trigger in values) {
      if (trigger.wireName == value) {
        return trigger;
      }
    }
    return null;
  }
}
