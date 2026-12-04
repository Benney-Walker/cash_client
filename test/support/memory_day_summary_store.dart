part of 'fakes.dart';

/// In-memory [DaySummaryStore] for tests.
class MemoryDaySummaryStore implements DaySummaryStore {
  MemoryDaySummaryStore([this.saved]);

  SavedDaySummary? saved;

  @override
  Future<SavedDaySummary?> read() async => saved;

  @override
  Future<void> save(SavedDaySummary saved) async {
    this.saved = saved;
  }

  @override
  Future<void> clear() async {
    saved = null;
  }
}
