part of 'home_screen.dart';

class _RecentListState extends State<_RecentList> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(_RecentList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  /// Ticks every second only while a countdown is showing.
  void _syncTicker() {
    final now = widget.now();
    final counting = widget.payments.any(
      (p) => p.phonePayment?.isCorrectable(now) ?? false,
    );
    if (counting && _ticker == null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) {
          return;
        }
        setState(() {});
        _syncTicker();
      });
    } else if (!counting) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now();
    return Column(
      children: [
        for (var i = 0; i < widget.payments.length; i++) ...[
          PaymentRow(
            key: Key('home.recent.$i'),
            payment: widget.payments[i],
            now: now,
            onTap: widget.payments[i].phonePayment == null
                ? null
                : widget.onOpenOutbox,
          ),
          const Divider(height: 1),
        ],
      ],
    );
  }
}
