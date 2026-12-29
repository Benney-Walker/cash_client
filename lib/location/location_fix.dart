part of 'location_platform.dart';

/// One reading from the phone's location.
@immutable
class LocationFix {
  const LocationFix({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    this.takenAt,
  });

  final double latitude;
  final double longitude;
  final double accuracyMeters;

  /// When the phone took a remembered position (its last known one), in
  /// UTC. Null for a reading that has just come in.
  final DateTime? takenAt;
}
