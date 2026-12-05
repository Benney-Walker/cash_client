part of 'outbox_screen.dart';

/// Member, type and amount: the first line of every outbox row.
class _PaymentLine extends StatelessWidget {
  const _PaymentLine({required this.payment, this.trailing});

  final OutboxPayment payment;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(payment.memberName, style: textTheme.titleSmall),
              Text(
                '${payment.type.label} · ${payment.accountNumber}',
                style: textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              payment.amount.format(),
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (trailing != null) ...[const SizedBox(height: 4), trailing!],
          ],
        ),
      ],
    );
  }
}
