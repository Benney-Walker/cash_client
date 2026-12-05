part of 'payment_saved_screen.dart';

class _PaymentSavedScreenState extends State<PaymentSavedScreen> {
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
    final gradients = AppGradients.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final payment = _payment;
    final now = widget.outbox.now();
    final left = payment.timeLeft(now);
    final correctable = !_sent && payment.isCorrectable(now);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: PopScope(
        // Back goes home, not to the confirm screen, so the same payment
        // can't be recorded again by accident.
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            widget.onDone();
          }
        },
        child: Scaffold(
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              GradientWash(
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(24)),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    MediaQuery.paddingOf(context).top + 32,
                    16,
                    28,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.phone_android_outlined,
                        size: 44,
                        color: gradients.panelText,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Saved on this phone',
                        key: const Key('saved.title'),
                        style: textTheme.titleLarge?.copyWith(
                          color: gradients.panelText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        payment.amount.format(),
                        key: const Key('saved.amount'),
                        style: textTheme.headlineMedium?.copyWith(
                          color: gradients.panelText,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        '${payment.type.description} · ${payment.memberName}',
                        key: const Key('saved.line'),
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium
                            ?.copyWith(color: gradients.panelTextSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _sent
                          ? const OutboxStatusChip.sent()
                          : OutboxStatusChip(payment: payment, now: now),
                    ),
                    const SizedBox(height: 12),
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
                      style: textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Account ${payment.accountNumber}',
                      key: const Key('saved.account'),
                      style: textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    if (correctable) ...[
                      OutlinedButton(
                        key: const Key('saved.correct'),
                        onPressed: () => widget.onCorrect(payment),
                        child: Text(
                          'Correct · ${formatCountdown(left)} left',
                          style: const TextStyle(
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    OutlinedButton(
                      key: const Key('saved.done'),
                      onPressed: widget.onDone,
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
