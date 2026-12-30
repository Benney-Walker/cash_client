part of 'collector_models.dart';

/// A daily submission, from `/api/v1/collectors/me/submissions`.
@immutable
class DaySubmission {
  const DaySubmission({
    required this.id,
    required this.status,
    required this.paymentCount,
    required this.expectedAmount,
    required this.failedCount,
    required this.failedAmount,
    this.submittedAt,
    this.collectionDate,
    this.countedAmount,
    this.approvedAt,
  });

  final String id;
  final SubmissionStatus status;

  /// When the collector submitted, in UTC.
  final DateTime? submittedAt;

  /// The day it covers, as a UTC midnight (Accra is UTC). One submission
  /// per day since banking PR #46 (30 Dec 2026); a missed day can be
  /// submitted later, so it can differ from [submittedAt]'s day. Null from
  /// a backend before that change.
  final DateTime? collectionDate;

  /// Completed payments, whose total is the cash to hand in.
  final int paymentCount;
  final Cedis expectedAmount;

  /// Failed payments, counted separately for the approver.
  final int failedCount;
  final Cedis failedAmount;

  /// The cash the approver counted; null until approved.
  final Cedis? countedAmount;

  /// When it was approved, in UTC; null until then.
  final DateTime? approvedAt;

  bool get isWaiting => status == SubmissionStatus.submitted;

  /// Whether it covers [day] (Accra time). Without [collectionDate] (an
  /// older backend, one submission at a time) it's taken as the day's.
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

  /// `YYYY-MM-DD` as a UTC midnight; null if it isn't one.
  static DateTime? parseDate(Object? value) {
    if (value is! String) {
      return null;
    }
    final date = DateTime.tryParse(value);
    return date == null ? null : DateTime.utc(date.year, date.month, date.day);
  }

  static DaySubmission? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }
    final id = json['submissionId'];
    final paymentCount = json['paymentCount'];
    final expected = Cedis.fromJson(json['expectedAmount']);
    final failedCount = json['failedCount'];
    final failedAmount = Cedis.fromJson(json['failedAmount']) ?? Cedis.zero;
    if (id is! String ||
        paymentCount is! int ||
        expected == null ||
        failedCount is! int) {
      return null;
    }
    return DaySubmission(
      id: id,
      status: SubmissionStatus.fromWire(json['status']),
      submittedAt: parseServerTime(json['submittedAt']),
      collectionDate: parseDate(json['collectionDate']),
      paymentCount: paymentCount,
      expectedAmount: expected,
      failedCount: failedCount,
      failedAmount: failedAmount,
      countedAmount: Cedis.fromJson(json['countedAmount']),
      approvedAt: parseServerTime(json['approvedAt']),
    );
  }
}
