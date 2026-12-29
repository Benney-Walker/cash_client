part of 'correct_payment.dart';

class _CorrectPaymentScreenState extends State<_CorrectPaymentScreen> {
  Timer? _ticker;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _save(PaymentDraft draft) async {
    if (_saving) {
      return;
    }
    _saving = true;
    final payment = widget.payment;
    final unchanged = draft.account.accountNumber == payment.accountNumber &&
        draft.amount == payment.amount;
    if (unchanged) {
      widget.onDone('Nothing changed.');
      return;
    }
    bool saved;
    try {
      saved = await widget.outbox.correct(
        payment.idempotencyKey,
        account: draft.account,
        amount: draft.amount,
      );
    } catch (_) {
      saved = false;
    }
    if (!mounted) {
      return;
    }
    widget.onDone(saved ? 'Correction saved.' : _tooLate);
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.payment.timeLeft(widget.outbox.now());
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    return RecordPaymentScreen(
      member: widget.member,
      title: 'Correct payment',
      actionLabel: 'Save correction',
      showNote: false,
      initialType: widget.payment.type,
      initialAmount: widget.payment.amount,
      banner: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: brand.note,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        ),
        child: Row(
          children: [
            Icon(Icons.schedule, size: 18, color: brand.onNote),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                left > Duration.zero
                    ? '${formatCountdown(left)} left to correct'
                    : "The time to correct it is up: it's sent as it was",
                key: const Key('correct.timeLeft'),
                style: textTheme.bodyMedium?.copyWith(
                  color: brand.onNote,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
      onContinue: (_, draft) => _save(draft),
    );
  }
}
