part of 'payment_saved_screen.dart';

class _PaymentSavedScreenState extends State<PaymentSavedScreen> {
  static const _iconCircleSize = 52.0;

  Timer? _ticker;
  late OutboxPayment _payment = widget.payment;
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    widget.outbox.addListener(_follow);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    widget.outbox.removeListener(_follow);
    _ticker?.cancel();
    super.dispose();
  }

  void _follow() {
    final latest = widget.outbox.find(widget.payment.idempotencyKey);
    setState(() {
      if (latest != null) {
        _payment = latest;
        _sent = false;
      } else {
        // Gone from the outbox: the backend has it.
        _sent = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final scheme = theme.colorScheme;
    final payment = _payment;
    final now = widget.outbox.now();
    final left = payment.timeLeft(now);
    final correctable = !_sent && payment.isCorrectable(now);

    return PopScope(
      // Back goes home, not to the confirm screen, so the same payment
      // can't be recorded again by accident.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          widget.onDone();
        }
      },
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScreenHeader(title: 'Payment recorded', showBack: false),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pagePadding,
                  28,
                  AppTheme.pagePadding,
                  16,
                ),
                children: [
                  Center(
                    child: Container(
                      width: _iconCircleSize,
                      height: _iconCircleSize,
                      decoration: const BoxDecoration(
                        color: AppColors.yellow,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.phone_android_outlined,
                        size: 26,
                        color: AppColors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Saved on this phone',
                    key: const Key('saved.title'),
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    payment.amount.format(),
                    key: const Key('saved.amount'),
                    textAlign: TextAlign.center,
                    style: textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 36,
                      letterSpacing: -0.5,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 16),
                  QuietCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _DetailRow(
                          label: 'Member',
                          value: Text(
                            payment.memberName,
                            key: const Key('saved.member'),
                          ),
                        ),
                        const Divider(height: 1),
                        _DetailRow(
                          label: payment.type.description,
                          value: Text(
                            'Account ${payment.accountNumber}',
                            key: const Key('saved.account'),
                          ),
                        ),
                        const Divider(height: 1),
                        _DetailRow(
                          label: 'Status',
                          value: _sent
                              ? const OutboxStatusChip.sent()
                              : OutboxStatusChip(payment: payment, now: now),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _sent
                        ? "The server has the payment. The member's balance "
                            'is updated and they get an SMS.'
                        : "It's kept on this phone for 5 minutes so you can "
                            "correct it, then sent once you're online. The "
                            "member's balance and SMS follow when the "
                            'server has it. You can follow it in Outbox on '
                            'the home screen.',
                    key: const Key('saved.explanation'),
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(
                AppTheme.pagePadding,
                0,
                AppTheme.pagePadding,
                16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PrimaryButton(
                    key: const Key('saved.done'),
                    onPressed: widget.onDone,
                    child: const Text('Done'),
                  ),
                  if (correctable) ...[
                    const SizedBox(height: 6),
                    TextButton(
                      key: const Key('saved.correct'),
                      onPressed: () => widget.onCorrect(payment),
                      child: Text(
                        'Correct · ${formatCountdown(left)} left',
                        style: const TextStyle(
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
