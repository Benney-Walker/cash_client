part of 'collector_models.dart';

/// The collector's payments for a day with totals, from
/// `GET /api/v1/collectors/me/payments` (backend PR #14). Payments are final on
/// arrival (COMPLETED, or FAILED when the account was frozen meanwhile);
/// totals leave out FAILED ones.
@immutable
class CollectorDaySummary {
  const CollectorDaySummary({
    required this.count,
    required this.savingsTotal,
    required this.sharesTotal,
    required this.total,
    required this.payments,
  });

  final int count;
  final Cedis savingsTotal;
  final Cedis sharesTotal;
  final Cedis total;

  /// Newest first.
  final List<CollectorPayment> payments;

  static CollectorDaySummary? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }
    final count = json['count'];
    final savings = Cedis.fromJson(json['savingsTotal']);
    final shares = Cedis.fromJson(json['sharesTotal']);
    final total = Cedis.fromJson(json['total']);
    final rawPayments = json['payments'];
    if (count is! int ||
        savings == null ||
        shares == null ||
        total == null ||
        rawPayments is! List) {
      return null;
    }
    final payments = <CollectorPayment>[];
    for (final entry in rawPayments) {
      final payment = CollectorPayment.fromJson(entry);
      if (payment == null) {
        return null;
      }
      payments.add(payment);
    }
    return CollectorDaySummary(
      count: count,
      savingsTotal: savings,
      sharesTotal: shares,
      total: total,
      payments: List.unmodifiable(payments),
    );
  }

  /// The same shape [fromJson] reads, for keeping on the phone.
  Map<String, Object?> toJson() => {
        'count': count,
        'savingsTotal': savingsTotal.toDecimalString(),
        'sharesTotal': sharesTotal.toDecimalString(),
        'total': total.toDecimalString(),
        'payments': [for (final payment in payments) payment.toJson()],
      };
}
