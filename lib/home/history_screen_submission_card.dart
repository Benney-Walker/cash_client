part of 'history_screen.dart';

/// The day's submission: waiting with the cash to hand in, or approved
/// with the cash counted.
class _SubmissionCard extends StatelessWidget {
  const _SubmissionCard({required this.submission});

  final DaySubmission submission;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final status = AppStatusColors.of(context);
    final approved = submission.status == SubmissionStatus.approved;
    final submittedAt = submission.submittedAt;
    final approvedAt = submission.approvedAt;
    final (IconData icon, String state, Color fg, Color bg) = approved
        ? (
            Icons.check_circle_outline,
            approvedAt == null
                ? 'Approved'
                : 'Approved ${clockTime(approvedAt)}',
            status.success,
            status.successContainer,
          )
        : (
            Icons.schedule,
            'Waiting for approval',
            status.warning,
            status.warningContainer,
          );
    final cash = approved
        ? 'Counted ${(submission.countedAmount ?? submission.expectedAmount).format()}'
        : '${submission.expectedAmount.format()} to hand in';
    final failed = submission.failedCount == 0
        ? ''
        : ' · ${submission.failedCount} failed';

    return Card(
      key: const Key('history.submission'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.send_outlined, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    submittedAt == null
                        ? 'Submitted'
                        : 'Submitted ${clockTime(submittedAt)}',
                    style: textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 4),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 14, color: fg),
                          const SizedBox(width: 4),
                          Text(
                            state,
                            style: textTheme.labelMedium?.copyWith(
                              color: fg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$cash · ${paymentCountLabel(submission.paymentCount)}'
                    '$failed',
                    style: textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
