part of 'outbox_screen.dart';

/// A refused payment: a red-outlined card with the backend's reason and
/// when it was recorded, refused and last tried.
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: status.dangerContainer,
        border: Border.all(color: status.danger, width: 1.5),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.block, size: 14, color: status.danger),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Refused · report to your admin',
                  key: const Key('outbox.refusedLabel'),
                  style: textTheme.labelSmall?.copyWith(
                    color: status.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _PaymentLine(payment: payment),
          const SizedBox(height: 6),
          Text(
            payment.refusalReason!,
            style: textTheme.bodyMedium?.copyWith(
              color: status.danger,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [
              'Recorded ${clockTime(payment.createdAt)}',
              if (refusedAt != null) 'refused ${clockTime(refusedAt)}',
              if (triedAt != null && triedAt != refusedAt)
                'last tried ${clockTime(triedAt)}',
            ].join(' · '),
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
