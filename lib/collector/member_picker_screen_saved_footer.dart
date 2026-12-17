part of 'member_picker_screen.dart';

class _SavedFooter extends StatelessWidget {
  const _SavedFooter({required this.savedAt, required this.empty});

  final DateTime savedAt;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: scheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pagePadding,
        16,
        AppTheme.pagePadding,
        24,
      ),
      child: Column(
        children: [
          if (empty) ...[
            Text('No member matches that search.',
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
          ],
          Text(
            'List saved for offline · updated ${describeSavedAt(savedAt)}',
            key: const Key('picker.savedAt'),
            textAlign: TextAlign.center,
            style: style,
          ),
        ],
      ),
    );
  }
}
