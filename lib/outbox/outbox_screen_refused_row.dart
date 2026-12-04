part of 'outbox_screen.dart';

class _RefusedRow extends StatelessWidget {
  const _RefusedRow({super.key, required this.payment});

  final OutboxPayment payment;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final refusedAt = payment.refusedAt;
    final triedAt = payment.lastTriedAt;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PaymentLine(payment: payment),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.block, size: 16, color: status.danger),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    payment.refusalReason!,
                    style: textTheme.bodyMedium?.copyWith(color: status.danger),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                'Recorded ${clockTime(payment.createdAt)}',
                if (refusedAt != null) 'refused ${clockTime(refusedAt)}',
                if (triedAt != null && triedAt != refusedAt)
                  'last tried ${clockTime(triedAt)}',
              ].join(' · '),
              style:
                  textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
