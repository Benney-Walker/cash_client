part of 'settings_screen.dart';

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.appInfo});

  final AppInfo appInfo;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('About', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            if (appInfo.creditUnionName.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Credit union',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      appInfo.creditUnionName,
                      key: const Key('settings.creditUnion'),
                      textAlign: TextAlign.end,
                      style: textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Version',
                    style: textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                Text(
                  appInfo.versionLabel,
                  key: const Key('settings.version'),
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
