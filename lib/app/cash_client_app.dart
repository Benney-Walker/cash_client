import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../settings/theme_controller.dart';
import '../theme/app_theme.dart';

/// The app's theme and title around [home], following the light/dark
/// choice in Settings.
class CashClientApp extends StatelessWidget {
  const CashClientApp({super.key, required this.theme, required this.home});

  static const _title = 'Cash Client';

  final ThemeController theme;
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: theme,
      builder: (context, _) => MaterialApp(
        title: _title,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: theme.mode,
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.systemBars(
            darkIcons: Theme.of(context).brightness == Brightness.light,
          ),
          child: child ?? const SizedBox.shrink(),
        ),
        home: home,
      ),
    );
  }
}
