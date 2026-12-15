part of 'submit_day_screen.dart';

/// The waiting submission, in the header (design B): the chip, the cash to
/// hand in and when it was submitted.
class _WaitingCard extends StatelessWidget {
  const _WaitingCard({required this.submission});

  final DaySubmission submission;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    final submittedAt = submission.submittedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: brand.mark,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.hourglass_top, size: 15, color: brand.onMark),
                const SizedBox(width: 6),
                Text(
                  'Waiting for approval',
                  key: const Key('submit.waiting'),
                  style: TextStyle(
                    color: brand.onMark,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Cash to hand in',
          style: textTheme.bodySmall?.copyWith(
            color: brand.onHeaderSubtle,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        Text(
          submission.expectedAmount.format(),
          key: const Key('submit.expected'),
          style: textTheme.headlineLarge?.copyWith(
            color: brand.onHeader,
            fontWeight: FontWeight.w800,
            fontSize: 36,
            letterSpacing: -0.5,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (submittedAt != null)
          Text(
            'Submitted ${clockTime(submittedAt)}',
            style: textTheme.bodyMedium?.copyWith(color: brand.onHeader),
          ),
      ],
    );
  }
}
