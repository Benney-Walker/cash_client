part of 'today.dart';

/// One row of home's recent list.
@immutable
class RecentPayment {
  const RecentPayment({
    required this.idempotencyKey,
    required this.memberName,
    required this.type,
    required this.accountNumber,
    required this.amount,
    required this.createdAt,
    required this.state,
    this.failureReason,
    this.phonePayment,
  });

  factory RecentPayment.onPhone(OutboxPayment payment) => RecentPayment(
        idempotencyKey: payment.idempotencyKey,
        memberName: payment.memberName,
        type: payment.type,
        accountNumber: payment.accountNumber,
        amount: payment.amount,
        createdAt: payment.createdAt,
        state: payment.isRefused ? RecentState.refused : RecentState.onPhone,
        phonePayment: payment,
      );

  factory RecentPayment.fromServer(CollectorPayment payment) => RecentPayment(
        idempotencyKey: payment.idempotencyKey,
        memberName: payment.memberName,
        type: payment.type,
        accountNumber: payment.accountNumber,
        amount: payment.amount,
        // Every payment the server lists has its phone time; the receipt
        // time is a stand-in only for a malformed record.
        createdAt: payment.createdAt ??
            payment.receivedAt ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        state: switch (payment.status) {
          PaymentStatus.completed => RecentState.completed,
          PaymentStatus.failed => RecentState.failed,
          _ => RecentState.other,
        },
        failureReason: payment.failureReason,
      );

  final String idempotencyKey;
  final String memberName;
  final PaymentType type;
  final String accountNumber;
  final Cedis amount;
  final DateTime createdAt;
  final RecentState state;

  /// Why the server couldn't apply it, for a failed payment.
  final String? failureReason;

  /// The phone's copy, for a payment still on the phone (its countdown).
  final OutboxPayment? phonePayment;
}
