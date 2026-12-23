part of 'collector_models.dart';

/// A member as a collector may see them: the name and the accounts they can
/// record against, nothing else (owner decision 2026-11-07).
@immutable
class CollectorMember {
  const CollectorMember({required this.name, required this.accounts});

  final String name;
  final List<MemberAccount> accounts;

  MemberAccount? accountFor(PaymentType type) {
    for (final account in accounts) {
      if (account.type == type) {
        return account;
      }
    }
    return null;
  }

  /// Payment types this member has an account for, savings first.
  List<PaymentType> get paymentTypes => [
        for (final type in PaymentType.values)
          if (accountFor(type) != null) type,
      ];

  /// Parses one entry of `GET /api/v1/collectors/me/members`:
  /// `{memberName, accounts: [{accountNumber, accountType}]}`. Accounts of
  /// any other type are skipped. Returns null if the entry is malformed.
  static CollectorMember? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }
    final name = json['memberName'];
    final accounts = json['accounts'];
    if (name is! String || accounts is! List) {
      return null;
    }
    final parsed = <MemberAccount>[];
    for (final entry in accounts) {
      if (entry is! Map<String, dynamic>) {
        continue;
      }
      final number = entry['accountNumber'];
      final type = PaymentType.fromWire(entry['accountType']);
      if (number is String && number.isNotEmpty && type != null) {
        parsed.add(MemberAccount(accountNumber: number, type: type));
      }
    }
    return CollectorMember(name: name, accounts: List.unmodifiable(parsed));
  }
}
