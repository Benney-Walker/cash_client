part of 'day_closure.dart';

/// The phone's note of a submission waiting for approval.
@immutable
class SubmittedDay {
  const SubmittedDay({
    required this.staffId,
    required this.submissionId,
    this.collectionDate,
  });

  final String staffId;
  final String submissionId;

  /// The day it covers (UTC midnight); null in a note saved before banking
  /// PR #46, or from a backend without it, taken as today's.
  final DateTime? collectionDate;

  /// Whether the note is about [day] (Accra time).
  bool isFor(DateTime day) {
    final date = collectionDate;
    if (date == null) {
      return true;
    }
    final utc = day.toUtc();
    return date.year == utc.year &&
        date.month == utc.month &&
        date.day == utc.day;
  }

  @override
  bool operator ==(Object other) =>
      other is SubmittedDay &&
      other.staffId == staffId &&
      other.submissionId == submissionId &&
      other.collectionDate == collectionDate;

  @override
  int get hashCode => Object.hash(staffId, submissionId, collectionDate);
}
