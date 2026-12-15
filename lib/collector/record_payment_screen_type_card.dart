part of 'record_payment_screen.dart';

/// "Savings deposit" or "Share purchase" with its account number. The
/// chosen one is outlined in the main colour on the soft yellow, with a
/// tick.
class _TypeCard extends StatelessWidget {
  const _TypeCard({
    super.key,
    required this.title,
    required this.account,
    required this.selected,
    required this.onTap,
  });

  static const _minHeight = 76.0;

  final String title;
  final String account;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      side: selected
          ? BorderSide(color: scheme.primary, width: 2)
          : BorderSide(color: scheme.outlineVariant, width: 1.5),
    );

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? brand.note : scheme.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: textTheme.titleSmall?.copyWith(
                            color: selected ? brand.onNote : scheme.onSurface,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (selected)
                        Icon(Icons.check, size: 18, color: brand.onNote),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Account $account',
                    style: textTheme.bodySmall?.copyWith(
                      color: selected ? brand.onNote : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
