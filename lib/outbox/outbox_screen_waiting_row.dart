part of 'outbox_screen.dart';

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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PaymentLine(
              payment: payment,
              trailing: OutboxStatusChip(payment: payment, now: now),
            ),
            if (correctable)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: Key('outbox.correct.$index'),
                  onPressed: () => onCorrect(payment),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Correct'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
