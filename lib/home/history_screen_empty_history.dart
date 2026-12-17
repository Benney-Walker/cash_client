part of 'history_screen.dart';

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.filter, required this.today});

  final HistoryFilter filter;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
        child: Column(
          children: [
            Icon(Icons.history, size: 36, color: scheme.onSurfaceVariant),
            const SizedBox(height: 10),
            Text(
              today ? 'No ${filter.plural} yet' : 'No ${filter.plural} this day',
              key: const Key('history.empty'),
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              today
                  ? 'Payments the server has show here. Ones still on this '
                      'phone are on home and in the Outbox.'
                  : 'Nothing was recorded on this day.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
