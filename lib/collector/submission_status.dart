part of 'collector_models.dart';

/// The backend's `CollectorSubmissionStatus`. There's no rejection: the
/// approver records the cash counted (owner decision D35, 2026-11-15).
enum SubmissionStatus {
  submitted,
  approved,
  unknown;

  static SubmissionStatus fromWire(Object? value) => switch (value) {
        'SUBMITTED' => submitted,
        'APPROVED' => approved,
        _ => unknown,
      };
}
