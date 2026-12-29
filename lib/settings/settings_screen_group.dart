part of 'settings_screen.dart';

/// A labelled group of rows on a rounded grey card (design A, Ben 29 Dec
/// 2026), with hairlines between the rows.
class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.label, required this.rows});

  final String label;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final divided = <Widget>[];
    for (final row in rows) {
      if (divided.isNotEmpty) {
        divided.add(Divider(height: 1, color: scheme.outlineVariant));
      }
      divided.add(row);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            label.toUpperCase(),
            style: textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          child: ColoredBox(
            color: scheme.surfaceContainer,
            child: Column(children: divided),
          ),
        ),
      ],
    );
  }
}
