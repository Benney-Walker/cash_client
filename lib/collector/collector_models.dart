import 'package:flutter/foundation.dart';

import '../common/money.dart';

part 'member_account.dart';
part 'collector_member.dart';
part 'payment_status.dart';
part 'collector_payment.dart';
part 'collector_day_summary.dart';
part 'submission_status.dart';
part 'day_submission.dart';
part 'branch.dart';

/// The two kinds of payment a collector takes (backend `CollectorPaymentType`):
/// a deposit into the member's savings account, or a share purchase into
/// their shares account.
enum PaymentType {
  savings('SAVINGS', 'Savings', 'Savings deposit'),
  shares('SHARES', 'Shares', 'Share purchase');

  const PaymentType(this.wireName, this.label, this.description);

  /// As the backend writes it.
  final String wireName;

  /// Short label, for the type picker.
  final String label;

  /// What the payment is, for the confirm and saved screens.
  final String description;

  static PaymentType? fromWire(Object? value) {
    for (final type in values) {
      if (type.wireName == value) {
        return type;
      }
    }
    return null;
  }
}

/// A payment's state on the backend (`TransactionStatus`). A collector
/// payment is PENDING during its 10-minute correction window, then
/// COMPLETED (balance updated, member texted) or FAILED.
/// How long a new payment stays on the phone before it's sent (owner
/// decision 2026-11-23: 5 minutes; Ben cut it to 1 minute on 28 Dec 2026).
/// During it the collector can correct the amount or
/// the account in the app; it runs from when the payment was recorded, and
/// a correction doesn't restart it (owner decision 2026-11-24). The backend
/// counts no window: it applies a payment as soon as it arrives.
const holdWindow = Duration(minutes: 1);

/// A backend `LocalDateTime` such as `2026-11-15T10:10:00`, as a UTC
/// [DateTime]. The backend's clock is Africa/Accra time, which is UTC all
/// year, so a time without a zone is read as UTC.
DateTime? parseServerTime(Object? value) {
  if (value is! String || value.isEmpty) {
    return null;
  }
  final hasZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(value);
  return DateTime.tryParse(hasZone ? value : '${value}Z')?.toUtc();
}
