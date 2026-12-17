part of 'today.dart';

/// Today's summary as last downloaded, kept for offline.
@immutable
class SavedDaySummary {
  const SavedDaySummary({
    required this.staffId,
    required this.fetchedAt,
    required this.summary,
  });

  final String staffId;
  final DateTime fetchedAt;
  final CollectorDaySummary summary;
}
