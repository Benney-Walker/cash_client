import '../storage/app_database.dart';
import 'location_point.dart';

part 'sqlite_location_store.dart';

/// Location points kept on the phone until the backend has them, and for a
/// day after, so the app knows when it last had a location.
///
/// Points belong to the collector who was signed in when they were taken.
/// Like payments, unsent points stay on the phone through a sign-out and go
/// after the same collector signs in again.
abstract interface class LocationStore {
  /// Keeps [point] for [staffId].
  Future<void> add(String staffId, LocationPoint point);

  /// [staffId]'s points the backend doesn't have yet, oldest first.
  Future<List<LocationPoint>> unsent(String staffId, {int limit});

  /// The backend has these points.
  Future<void> markSent(List<int> ids, DateTime at);

  /// Drops points the backend will never take (it refused them).
  Future<void> remove(List<int> ids);

  /// When [staffId]'s latest point was taken, sent or not.
  Future<DateTime?> latestRecordedAt(String staffId);

  /// [staffId]'s latest point, sent or not; null if there's none.
  Future<LocationPoint?> latest(String staffId);

  /// Deletes points sent before [before]; they're only kept for
  /// [latestRecordedAt].
  Future<void> pruneSent(DateTime before);
}
