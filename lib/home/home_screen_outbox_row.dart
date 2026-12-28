part of 'home_screen.dart';

/// "Outbox · 3 waiting · 1 refused", opening the Outbox.
class _OutboxRow extends StatelessWidget {
  const _OutboxRow({
    required this.waiting,
    required this.refused,
    required this.onTap,
  });

  final int waiting;
  final int refused;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final status = AppStatusColors.of(context);
    final secondary =
        textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      side: BorderSide(color: scheme.outlineVariant, width: 1.5),
    );

    return Material(
      color: scheme.surfaceContainerLow,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('home.outbox'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.inbox_outlined, color: scheme.onSurface),
              const SizedBox(width: 12),
              Text(
                'Outbox',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 12),
              // The summary takes the rest of the row and wraps if it must.
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      if (waiting > 0)
                        TextSpan(text: '$waiting waiting', style: secondary),
                      if (waiting > 0 && refused > 0)
                        TextSpan(text: ' · ', style: secondary),
                      if (refused > 0) ...[
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(Icons.block, size: 14, color: status.danger),
                        ),
                        TextSpan(
                          text: ' $refused refused',
                          style: textTheme.bodyMedium?.copyWith(
                            color: status.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  key: const Key('home.outboxSummary'),
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: scheme.onSurface),
            ],
          ),
        ),
      ),
    );
  }
}
