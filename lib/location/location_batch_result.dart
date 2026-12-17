part of 'location_point.dart';

/// What the backend did with a batch of points.
@immutable
class LocationBatchResult {
  const LocationBatchResult({required this.stored, required this.duplicates});

  /// New points saved.
  final int stored;

  /// Points it already had (a batch sent again), stored once.
  final int duplicates;
}
