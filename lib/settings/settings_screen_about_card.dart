part of 'settings_screen.dart';

/// "About": the credit union and the installed version, as rows.
class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.appInfo});

  final AppInfo appInfo;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final label = textTheme.bodyLarge?.copyWith(
      color: scheme.onSurfaceVariant,
      fontSize: 15,
    );
    final value = textTheme.bodyLarge?.copyWith(
      fontWeight: FontWeight.w600,
      fontSize: 15,
    );
    final rowEdge = BoxDecoration(
      border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'About',
          style: textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        if (appInfo.creditUnionName.isNotEmpty)
          DecoratedBox(
            decoration: rowEdge,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(child: Text('Credit union', style: label)),
                  Flexible(
                    child: Text(
                      appInfo.creditUnionName,
                      key: const Key('settings.creditUnion'),
                      textAlign: TextAlign.end,
                      style: value,
                    ),
                  ),
                ],
              ),
            ),
          ),
        DecoratedBox(
          decoration: rowEdge,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(child: Text('Version', style: label)),
                Text(
                  appInfo.versionLabel,
                  key: const Key('settings.version'),
                  style: value,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
