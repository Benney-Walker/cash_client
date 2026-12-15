part of 'submit_day_screen.dart';

class _WaitingDetails extends StatelessWidget {
  const _WaitingDetails({required this.submission});

  final DaySubmission submission;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CountRow(label: 'Payments', value: '${submission.paymentCount}'),
        if (submission.failedCount > 0)
          _CountRow(
            label: 'Failed (not in the cash total)',
            value: '${submission.failedCount} · '
                '${submission.failedAmount.format()}',
            danger: true,
          ),
        const SizedBox(height: 16),
        Text(
          'Hand the cash to your agent or an administrator. No more payments '
          "can be recorded until it's approved. Approval signs you out until "
          'tomorrow.',
          key: const Key('submit.waitingText'),
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
