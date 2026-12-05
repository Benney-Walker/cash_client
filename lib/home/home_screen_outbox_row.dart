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

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: const Key('home.outbox'),
        onTap: onTap,
        leading: Icon(Icons.outbox_outlined, color: scheme.primary),
        title: const Text('Outbox'),
        subtitle: Text.rich(
          TextSpan(
            children: [
              if (waiting > 0) TextSpan(text: '$waiting waiting', style: secondary),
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
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
