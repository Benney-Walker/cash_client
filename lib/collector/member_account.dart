part of 'collector_models.dart';

/// One of a member's accounts a collector can pay into. The backend only
/// sends savings and shares accounts here, so each maps to a [PaymentType].
@immutable
class MemberAccount {
  const MemberAccount({required this.accountNumber, required this.type});

  final String accountNumber;
  final PaymentType type;

  @override
  bool operator ==(Object other) =>
      other is MemberAccount &&
      other.accountNumber == accountNumber &&
      other.type == type;

  @override
  int get hashCode => Object.hash(accountNumber, type);
}
