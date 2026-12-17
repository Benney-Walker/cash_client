part of 'settings_screen.dart';

/// "Appearance": System / Light / Dark on a grey track with the chosen part
/// in yellow (the theme's switch style), and what the choice means.
class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard({required this.theme});

  static const _trackPadding = 4.0;

  final ThemeController theme;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: theme,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Appearance',
            style: textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppTheme.controlRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(_trackPadding),
              child: SegmentedButton<ThemeMode>(
                key: const Key('settings.themeMode'),
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('System')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ],
                selected: {theme.mode},
                onSelectionChanged: (selection) =>
                    theme.setMode(selection.single),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _describe(theme.mode),
            key: const Key('settings.themeModeHint'),
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  static String _describe(ThemeMode mode) => switch (mode) {
        ThemeMode.system => "Matches your phone's light or dark setting.",
        ThemeMode.light => 'Always light. Easiest to read in bright sunlight.',
        ThemeMode.dark => 'Always dark.',
      };
}
