part of 'history_screen.dart';

/// The day's submission on a grey card: when it was submitted, a chip
/// saying approved or waiting, and the cash counted or to hand in.
class _SubmissionCard extends StatelessWidget {
  const _SubmissionCard({required this.submission});

  final DaySubmission submission;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final status = AppStatusColors.of(context);
    final brand = AppBrand.of(context);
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
            brand.onNote,
            brand.note,
          );
    final cash = approved
        ? 'Counted ${(submission.countedAmount ?? submission.expectedAmount).format()}'
        : '${submission.expectedAmount.format()} to hand in';
    final failed = submission.failedCount == 0
        ? ''
        : ' · ${submission.failedCount} failed';

    return QuietCard(
      key: const Key('history.submission'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  submittedAt == null
                      ? 'Submitted'
                      : 'Submitted ${clockTime(submittedAt)}',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 13, color: fg),
                      const SizedBox(width: 4),
                      Text(
                        state,
                        style: textTheme.labelSmall?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$cash · ${paymentCountLabel(submission.paymentCount)}$failed',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
