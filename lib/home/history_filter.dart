part of 'history_screen.dart';

/// Which records the history shows.
///
/// The filters from the approved design (Y1), less Withdrawals: collector
/// withdrawal requests were removed (owner decision 2026-11-15). Deposits
/// are savings deposits and Shares are share purchases, the backend's two
/// collector payment types.
enum HistoryFilter {
  all('All', 'payments'),
  deposits('Deposits', 'deposits'),
  shares('Shares', 'share payments');

  const HistoryFilter(this.label, this.plural);

  final String label;

  /// For the empty state: "No share payments yet".
  final String plural;

  bool matches(CollectorPayment payment) => switch (this) {
        HistoryFilter.all => true,
        HistoryFilter.deposits => payment.type == PaymentType.savings,
        HistoryFilter.shares => payment.type == PaymentType.shares,
      };
}
