part of 'submit_day_screen.dart';

/// Today's total and count, in the header (design B).
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.summary});

  final CollectorDaySummary summary;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Today's collections",
          style: textTheme.bodySmall?.copyWith(
            color: brand.onHeaderSubtle,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          summary.total.format(),
          key: const Key('submit.total'),
          style: textTheme.headlineLarge?.copyWith(
            color: brand.onHeader,
            fontWeight: FontWeight.w800,
            fontSize: 36,
            letterSpacing: -0.5,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          summary.count == 1 ? '1 payment' : '${summary.count} payments',
          style: textTheme.bodyMedium?.copyWith(color: brand.onHeader),
        ),
      ],
    );
  }
}
