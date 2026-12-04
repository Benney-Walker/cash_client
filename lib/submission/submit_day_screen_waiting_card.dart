part of 'submit_day_screen.dart';

class _WaitingCard extends StatelessWidget {
  const _WaitingCard({required this.submission});

  final DaySubmission submission;

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);
    final status = AppStatusColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final label = textTheme.bodySmall?.copyWith(color: gradients.panelText);
    final submittedAt = submission.submittedAt;
    return GlassCard(
      padding: const EdgeInsets.all(14),
      radius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: status.warningContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.hourglass_top, size: 16, color: status.warning),
                  const SizedBox(width: 6),
                  Text(
                    'Waiting for approval',
                    key: const Key('submit.waiting'),
                    style: TextStyle(
                      color: status.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('Cash to hand in', style: label),
          Text(
            submission.expectedAmount.format(),
            key: const Key('submit.expected'),
            style: textTheme.headlineMedium?.copyWith(
              color: gradients.panelText,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (submittedAt != null)
            Text('Submitted ${clockTime(submittedAt)}', style: label),
        ],
      ),
    );
  }
}
