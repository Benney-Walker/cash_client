part of 'confirm_payment_screen.dart';

class _ConfirmPaymentScreenState extends State<ConfirmPaymentScreen> {
  // One key for this payment, made when the screen opens: it goes with
  // every send, so the backend never records the payment twice. Saving the
  // same key twice keeps one copy. Editing goes back a screen and makes a
  // new payment, with a new key.
  final String _idempotencyKey = newIdempotencyKey();

  bool _saving = false;
  String? _error;

  static const _notSavedMessage =
      "The payment couldn't be saved on this phone. Tap Record payment to "
      "try again. It won't be recorded twice.";

  Future<void> _record() async {
    if (_saving) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await widget.save(widget.draft, _idempotencyKey);
      if (!mounted) {
        return;
      }
      widget.onSaved(context, saved);
    } catch (error, stack) {
      debugPrint('Payment not saved: $error\n$stack');
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        // No location: nothing was saved, and the message says what to do.
        _error = error is LocationUnavailable
            ? error.message
            : _notSavedMessage + (kDebugMode ? '\n\nDebug build: $error' : '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final label =
        textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 13);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(
            title: 'Confirm payment',
            below: MemberHeaderLine(
              name: draft.member.name,
              nameKey: const Key('confirm.memberName'),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppTheme.pagePadding,
                20,
                AppTheme.pagePadding,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                QuietCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(draft.type.description, style: label),
                      const SizedBox(height: 2),
                      Text(
                        'Account ${draft.account.accountNumber}',
                        key: const Key('confirm.account'),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Amount', style: label),
                      const SizedBox(height: 2),
                      Text(
                        draft.amount.format(),
                        key: const Key('confirm.amount'),
                        style: textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 36,
                          letterSpacing: -0.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (draft.note != null) ...[
                        const SizedBox(height: 16),
                        Text('Note', style: label),
                        const SizedBox(height: 2),
                        Text(draft.note!, style: textTheme.bodyLarge),
                      ],
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  _ErrorBanner(message: _error!),
                ],
                const SizedBox(height: 20),
                PrimaryButton(
                  key: const Key('confirm.record'),
                  // Stays enabled while saving so the spinner sits on the
                  // full colour; _record ignores repeat taps.
                  onPressed: _record,
                  child: _saving
                      ? SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: scheme.onPrimary,
                            semanticsLabel: 'Recording payment',
                          ),
                        )
                      : const Text('Record payment'),
                ),
                const SizedBox(height: 6),
                TextButton(
                  key: const Key('confirm.edit'),
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Edit'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
