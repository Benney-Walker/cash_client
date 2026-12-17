part of 'home_screen.dart';

/// Home's latest payments (design T1): initials, member, type, account and
/// time, the amount, and where it stands. A payment still on the phone
/// counts down its 5 minutes and opens the Outbox when tapped.
class _RecentList extends StatefulWidget {
  const _RecentList({
    required this.payments,
    required this.onOpenOutbox,
    required this.now,
  });

  final List<RecentPayment> payments;
  final VoidCallback? onOpenOutbox;
  final DateTime Function() now;

  @override
  State<_RecentList> createState() => _RecentListState();
}
