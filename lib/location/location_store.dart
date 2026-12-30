import 'package:sqflite/sqflite.dart';

import '../storage/app_database.dart';
import 'location_point.dart';

part 'sqlite_location_store.dart';

/// Location points kept on the phone until the backend has them, and for a
/// day after, so the app knows when it last had a location.
///
/// Only payment points go to the backend (Ben, 30 Dec 2026). The 5-minute
/// points stay on the phone, the latest [keptTrackedPoints] only, for a
/// payment that can't get a fresh reading (indoors) to use the most recent.
///
/// Points belong to the collector who was signed in when they were taken.
/// Like payments, unsent points stay on the phone through a sign-out and go
/// after the same collector signs in again.
abstract interface class LocationStore {
  /// How many 5-minute points are kept per person (Ben: "2 or 3").
  static const keptTrackedPoints = 3;

  /// Keeps [point] for [staffId]. A 5-minute point drops that person's
  /// older ones beyond [keptTrackedPoints].
  Future<void> add(String staffId, LocationPoint point);

  /// [staffId]'s payment points the backend doesn't have yet, oldest first.
  /// 5-minute points are never sent.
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
