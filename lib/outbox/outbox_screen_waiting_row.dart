part of 'outbox_screen.dart';

/// A payment waiting on the phone: a grey card with its status chip on top
/// and, while it can still be corrected, a Correct button.
class _WaitingRow extends StatelessWidget {
  const _WaitingRow({
    super.key,
    required this.index,
    required this.payment,
    required this.now,
    this.onCorrect,
  });

  final int index;
  final OutboxPayment payment;
  final DateTime now;
  final void Function(OutboxPayment payment)? onCorrect;

  @override
  Widget build(BuildContext context) {
    final onCorrect = this.onCorrect;
    final correctable = onCorrect != null && payment.isCorrectable(now);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: OutboxStatusChip(payment: payment, now: now),
          ),
          const SizedBox(height: 6),
          _PaymentLine(payment: payment),
          if (correctable) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                key: Key('outbox.correct.$index'),
                onPressed: () => onCorrect(payment),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, AppTheme.minTouchTarget),
                ),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Correct'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
