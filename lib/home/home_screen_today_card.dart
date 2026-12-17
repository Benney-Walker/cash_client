part of 'home_screen.dart';

/// Today's figures on the grey card (design T1, laid out as B): total,
/// savings and shares side by side, how many payments and how many are
/// still on the phone.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.today});

  final TodayView today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final secondary = textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w500,
      fontSize: 13,
    );
    final updated = todayUpdatedLabel(today);

    return QuietCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Today's collections",
            style: secondary?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            today.total.format(),
            key: const Key('home.todayTotal'),
            style: textTheme.headlineMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
              fontSize: 30,
              letterSpacing: -0.5,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _FigureTile(
                  key: const Key('home.todaySavings'),
                  label: 'Savings',
                  value: today.savings.format(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FigureTile(
                  key: const Key('home.todayShares'),
                  label: 'Shares',
                  value: today.shares.format(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            todayCountLabel(today),
            key: const Key('home.todayCount'),
            style: secondary,
          ),
          if (updated != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    updated,
                    key: const Key('home.todayUpdated'),
                    style: secondary,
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
