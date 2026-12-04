part of 'today.dart';

/// Home's figures at one moment.
@immutable
class TodayView {
  const TodayView({
    required this.savings,
    required this.shares,
    required this.count,
    required this.onPhone,
    required this.hasServerFigures,
    required this.updatedAt,
    required this.problem,
    required this.recent,
  });

  static const empty = TodayView(
    savings: Cedis.zero,
    shares: Cedis.zero,
    count: 0,
    onPhone: 0,
    hasServerFigures: false,
    updatedAt: null,
    problem: TodayProblem.none,
    recent: [],
  );

  final Cedis savings;
  final Cedis shares;
  Cedis get total => Cedis.pesewas(savings.pesewas + shares.pesewas);

  /// Payments today, failed ones included, as the server counts them.
  final int count;

  /// Of [count], how many are still on the phone (refused ones aren't
  /// counted).
  final int onPhone;

  /// False when the server's summary for today hasn't been seen (offline
  /// since the day began): the figures are the phone's only.
  final bool hasServerFigures;

  /// When the server's figures were downloaded.
  final DateTime? updatedAt;

  /// Why the last attempt to download them failed, if it did.
  final TodayProblem problem;

  /// Newest first, at most [TodayController.recentCount].
  final List<RecentPayment> recent;
}
