part of 'history_screen.dart';

/// The wash with the title and, on a glass strip, the day switcher and the
/// day's count and total.
class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader({
    required this.dayLabel,
    required this.countLabel,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  final String dayLabel;
  final String countLabel;
  final Cedis? total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);
    final textTheme = Theme.of(context).textTheme;
    // Everything on the glass uses panelText; see GlassCard.
    final onGlass = textTheme.bodyMedium?.copyWith(color: gradients.panelText);

    return WashHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'History',
              style: textTheme.titleLarge?.copyWith(
                color: gradients.panelText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
            radius: 14,
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      key: const Key('history.previousDay'),
                      tooltip: 'Previous day',
                      onPressed: onPrevious,
                      color: gradients.panelText,
                      disabledColor: gradients.panelText.withValues(alpha: 0.35),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        dayLabel,
                        key: const Key('history.day'),
                        textAlign: TextAlign.center,
                        style: onGlass?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      key: const Key('history.nextDay'),
                      tooltip: 'Next day',
                      onPressed: onNext,
                      color: gradients.panelText,
                      disabledColor: gradients.panelText.withValues(alpha: 0.35),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          countLabel,
                          key: const Key('history.count'),
                          style: onGlass,
                        ),
                      ),
                      Text(
                        total?.format() ?? '',
                        key: const Key('history.total'),
                        style: onGlass?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
