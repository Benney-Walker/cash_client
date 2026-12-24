part of 'location_tracker.dart';

/// Why a payment can't be recorded without a location.
class LocationUnavailable implements Exception {
  const LocationUnavailable(this.message);

  /// For the collector, as it's shown on the confirm screen.
  final String message;

  static const off = LocationUnavailable(
    'Location is off. Turn it on to record payments.',
  );

  static const noFix = LocationUnavailable(
    "Can't find your location. Step outside and try again.",
  );

  @override
  String toString() => message;
}
