part of 'outbox_store.dart';

/// A recorded payment, kept on the phone until the backend has it.
///
/// Every payment starts here (owner decision 2026-11-23): it's held for 5
/// minutes, during which the collector can correct the amount or the
/// account, then sent with its phone times and applied by the backend on
/// arrival. Without a connection it simply waits longer.
@immutable
class OutboxPayment {
  const OutboxPayment({
    required this.idempotencyKey,
    required this.staffId,
    required this.memberName,
    required this.accountNumber,
    required this.type,
    required this.amount,
    required this.createdAt,
    DateTime? updatedAt,
    this.note,
    this.refusalReason,
    this.refusedAt,
    this.lastTriedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  /// Made on the confirm screen and sent with every attempt, so the backend
  /// never records it twice, even if an earlier attempt did get through.
  final String idempotencyKey;

  /// The collector who recorded it. Only their session sends it.
  final String staffId;
  final String memberName;
  final String accountNumber;
  final PaymentType type;
  final Cedis amount;
  final String? note;

  /// Phone time when the collector recorded it, in UTC. Sent as
  /// `createdAt`; it decides the collector's day on the backend.
  final DateTime createdAt;

  /// Phone time of the last correction, in UTC; [createdAt] if never
  /// corrected. Sent as `updatedAt`.
  final DateTime updatedAt;

  /// The backend's reason, once it has refused the payment.
  final String? refusalReason;
  final DateTime? refusedAt;

  /// The last time the app tried to send it, whatever the outcome.
  final DateTime? lastTriedAt;

  bool get isRefused => refusalReason != null;

  /// When its 5 minutes are up and it can be sent. Corrections don't move
  /// it (owner decision 2026-11-24).
  DateTime get dueAt => createdAt.add(holdWindow);

  bool isDue(DateTime now) => !now.isBefore(dueAt);

  /// Still inside its 5 minutes and not refused: the collector can correct
  /// it. (A refused payment was already sent; it can only be retried.)
  bool isCorrectable(DateTime now) => !isRefused && !isDue(now);

  /// Time left in its 5 minutes, never negative.
  Duration timeLeft(DateTime now) {
    final left = dueAt.difference(now);
    return left.isNegative ? Duration.zero : left;
  }
}
