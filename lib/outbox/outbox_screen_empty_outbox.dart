part of 'outbox_screen.dart';

class _EmptyOutbox extends StatelessWidget {
  const _EmptyOutbox();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_done_outlined,
              size: 32, color: scheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(
            'Everything has been sent',
            key: const Key('outbox.empty'),
            style: textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Payments saved on this phone without a connection show here '
            'until the server has them.',
            style: textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
