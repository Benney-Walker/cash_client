part of 'home_screen.dart';

/// Today's figures on a glass card (design T1): total, savings and shares,
/// how many payments and how many are still on the phone. All text uses the
/// panel's main colour: the secondary tone is too faint on the glass.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.today});

  final TodayView today;

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);
    final textTheme = Theme.of(context).textTheme;
    final label = textTheme.bodySmall?.copyWith(color: gradients.panelText);
    final figure = label?.copyWith(
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final updated = todayUpdatedLabel(today);

    return GlassCard(
      padding: const EdgeInsets.all(14),
      radius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Today's collections", style: label),
          const SizedBox(height: 2),
          Text(
            today.total.format(),
            key: const Key('home.todayTotal'),
            style: textTheme.headlineMedium?.copyWith(
              color: gradients.panelText,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 16,
            runSpacing: 2,
            children: [
              Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'Savings '),
                  TextSpan(text: today.savings.format(), style: figure),
                ]),
                key: const Key('home.todaySavings'),
                style: label,
              ),
              Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'Shares '),
                  TextSpan(text: today.shares.format(), style: figure),
                ]),
                key: const Key('home.todayShares'),
                style: label,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            todayCountLabel(today),
            key: const Key('home.todayCount'),
            style: label,
          ),
          if (updated != null) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.cloud_off_outlined,
                    size: 14, color: gradients.panelText),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    updated,
                    key: const Key('home.todayUpdated'),
                    style: label,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
