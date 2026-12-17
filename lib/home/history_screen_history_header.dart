part of 'history_screen.dart';

/// The header band (design A, owner 2026-12-14): the title, then round
/// previous/next buttons around the day, its total and its count.
class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader({
    required this.dayLabel,
    required this.countLabel,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  static const _disabledAlpha = 0.35;
  static const _buttonSize = 44.0;

  final String dayLabel;
  final String countLabel;
  final Cedis? total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    final subtle = textTheme.bodyMedium?.copyWith(
      color: brand.onHeaderSubtle,
      fontSize: 13,
    );
    final amount = total;
    final roundButton = IconButton.styleFrom(
      backgroundColor: brand.mark,
      foregroundColor: brand.onMark,
      disabledBackgroundColor: brand.mark.withValues(alpha: _disabledAlpha),
      disabledForegroundColor: brand.onMark.withValues(alpha: _disabledAlpha),
      fixedSize: const Size.square(_buttonSize),
    );

    return BrandHeader(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'History',
              style: textTheme.titleLarge?.copyWith(
                color: brand.onHeader,
                fontWeight: FontWeight.w800,
                fontSize: 22,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              IconButton(
                key: const Key('history.previousDay'),
                tooltip: 'Previous day',
                onPressed: onPrevious,
                style: roundButton,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      dayLabel,
                      key: const Key('history.day'),
                      textAlign: TextAlign.center,
                      style: textTheme.titleSmall?.copyWith(
                        color: brand.onHeader,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (amount != null) ...[
                          Text(
                            amount.format(),
                            key: const Key('history.total'),
                            style: subtle?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(' · ', style: subtle),
                        ],
                        Flexible(
                          child: Text(
                            countLabel,
                            key: const Key('history.count'),
                            overflow: TextOverflow.ellipsis,
                            style: subtle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('history.nextDay'),
                tooltip: 'Next day',
                onPressed: onNext,
                style: roundButton,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
