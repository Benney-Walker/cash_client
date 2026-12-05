part of 'submit_day_screen.dart';

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.summary});

  final CollectorDaySummary summary;

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);
    final textTheme = Theme.of(context).textTheme;
    final label = textTheme.bodySmall?.copyWith(color: gradients.panelText);
    return GlassCard(
      padding: const EdgeInsets.all(14),
      radius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Today's collections", style: label),
          const SizedBox(height: 2),
          Text(
            summary.total.format(),
            key: const Key('submit.total'),
            style: textTheme.headlineMedium?.copyWith(
              color: gradients.panelText,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            summary.count == 1 ? '1 payment' : '${summary.count} payments',
            style: label,
          ),
        ],
      ),
    );
  }
}
