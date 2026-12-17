part of 'today.dart';

abstract interface class DaySummaryStore {
  Future<SavedDaySummary?> read();
  Future<void> save(SavedDaySummary saved);
  Future<void> clear();
}
