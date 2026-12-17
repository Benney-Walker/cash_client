part of 'record_payment_screen.dart';

/// What the collector entered, passed on to the confirm screen.
@immutable
class PaymentDraft {
  const PaymentDraft({
    required this.member,
    required this.account,
    required this.amount,
    this.note,
  });

  final CollectorMember member;
  final MemberAccount account;
  final Cedis amount;
  final String? note;

  PaymentType get type => account.type;
}
