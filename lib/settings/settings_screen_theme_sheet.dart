part of 'settings_screen.dart';

/// The theme chooser the Theme row opens: System, Light or Dark, each with
/// what it means. Choosing one applies it and closes the sheet.
class _ThemeSheet extends StatelessWidget {
  const _ThemeSheet({required this.theme});

  final ThemeController theme;

  static String describe(ThemeMode mode) => switch (mode) {
        ThemeMode.system => "Matches your phone's light or dark setting.",
        ThemeMode.light => 'Always light. Easiest to read in bright sunlight.',
        ThemeMode.dark => 'Always dark.',
      };

  static String name(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'System',
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
      };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    // Scrolls on a short screen or with large text.
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                'Theme',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final mode in ThemeMode.values)
              ListTile(
                key: Key('settings.theme.${mode.name}'),
                minVerticalPadding: 10,
                leading: Icon(
                  mode == theme.mode
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: mode == theme.mode
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
                ),
                title: Text(
                  name(mode),
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(describe(mode)),
                onTap: () {
                  theme.setMode(mode);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}
