import 'package:cash_client/common/brand_header.dart';
import 'package:cash_client/common/initials_avatar.dart';
import 'package:cash_client/settings/settings_screen.dart';
import 'package:cash_client/settings/theme_controller.dart';
import 'package:cash_client/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

/// Settings, design A "grouped list" (Ben, 29 Dec 2026).
void main() {
  late MemoryThemeModeStore store;
  late ThemeController theme;
  late int signOuts;

  Future<void> pumpSettings(
    WidgetTester tester, {
    ThemeMode? saved,
    String roleName = 'Collector',
  }) async {
    store = MemoryThemeModeStore(saved);
    theme = ThemeController(store);
    signOuts = 0;
    await theme.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SettingsScreen(
          theme: theme,
          staffId: 'STF001',
          staffName: 'KOFI MENSAH',
          appInfo: testAppInfo,
          onSignOut: () => signOuts++,
          roleName: roleName,
        ),
      ),
    );
  }

  String themeName(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const Key('settings.themeName')))
      .data!;

  Future<void> openThemeChooser(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('settings.theme')));
    await tester.pumpAndSettle();
  }

  testWidgets('the Theme row shows the current choice', (tester) async {
    await pumpSettings(tester);
    expect(themeName(tester), 'System');
  });

  testWidgets('shows a saved choice', (tester) async {
    await pumpSettings(tester, saved: ThemeMode.light);
    expect(themeName(tester), 'Light');
  });

  testWidgets('the chooser shows the three choices and what they mean',
      (tester) async {
    await pumpSettings(tester);
    await openThemeChooser(tester);

    for (final mode in ['system', 'light', 'dark']) {
      expect(find.byKey(Key('settings.theme.$mode')), findsOneWidget);
    }
    expect(find.textContaining("phone's light or dark"), findsOneWidget);
    expect(find.textContaining('Always light'), findsOneWidget);
    expect(find.text('Always dark.'), findsOneWidget);
  });

  testWidgets('choosing dark applies and saves it and closes the chooser',
      (tester) async {
    await pumpSettings(tester);
    await openThemeChooser(tester);

    await tester.tap(find.byKey(const Key('settings.theme.dark')));
    await tester.pumpAndSettle();

    expect(theme.mode, ThemeMode.dark);
    expect(store.mode, ThemeMode.dark);
    expect(find.byKey(const Key('settings.theme.dark')), findsNothing);
    expect(themeName(tester), 'Dark');
  });

  testWidgets('each choice and the Theme row are at least 48dp tall',
      (tester) async {
    await pumpSettings(tester);
    expect(tester.getSize(find.byKey(const Key('settings.theme'))).height,
        greaterThanOrEqualTo(AppTheme.minTouchTarget));
    await openThemeChooser(tester);

    for (final mode in ['system', 'light', 'dark']) {
      expect(tester.getSize(find.byKey(Key('settings.theme.$mode'))).height,
          greaterThanOrEqualTo(AppTheme.minTouchTarget));
    }
  });

  testWidgets('shows who is signed in, in normal case', (tester) async {
    await pumpSettings(tester);

    expect(find.text('Kofi Mensah'), findsOneWidget);
    expect(find.text('Collector · Staff ID STF001'), findsOneWidget);
  });

  testWidgets('sign out calls back', (tester) async {
    await pumpSettings(tester);
    final signOut = find.byKey(const Key('settings.signOut'));

    await tester.ensureVisible(signOut);
    await tester.tap(signOut);

    expect(signOuts, 1);
  });

  testWidgets('the profile and initials sit in the header band',
      (tester) async {
    await pumpSettings(tester);

    for (final key in ['settings.staffName', 'settings.staffId']) {
      expect(
        find.descendant(
          of: find.byType(BrandHeader),
          matching: find.byKey(Key(key)),
        ),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(
        of: find.byType(BrandHeader),
        matching: find.byType(InitialsAvatar),
      ),
      findsOneWidget,
    );
    expect(find.text('KM'), findsOneWidget);
  });

  testWidgets('About shows the installed version', (tester) async {
    await pumpSettings(tester);
    final version = find.byKey(const Key('settings.version'));

    await tester.ensureVisible(version);

    expect(find.text('1.0.0'), findsOneWidget);
  });

  testWidgets('Powered by Bynex Labs sits right-aligned under the version',
      (tester) async {
    await pumpSettings(tester);
    final poweredBy = find.byKey(const Key('settings.poweredBy'));
    final version = find.byKey(const Key('settings.version'));

    expect(tester.getTopLeft(poweredBy).dy,
        greaterThan(tester.getBottomLeft(version).dy));
    final text = tester.widget<Text>(poweredBy);
    expect(text.textAlign, TextAlign.end);
    expect(text.style?.fontSize, 11);
  });

  testWidgets('fits a 360dp phone without overflow, in both themes, '
      'with large text too', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    for (final scale in [1.0, 1.6]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        theme = ThemeController(MemoryThemeModeStore(mode));
        await theme.load();
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            home: SettingsScreen(
              theme: theme,
              staffId: 'STF001',
              staffName: 'KOFI MENSAH',
              appInfo: testAppInfo.forCreditUnion(
                name: 'Tarkwa Credit Union Cooperative',
                backendBaseUrl: testBaseUrl,
              ),
              onSignOut: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  testWidgets('Your work names the credit union the phone is set up for',
      (tester) async {
    final theme = ThemeController(MemoryThemeModeStore());
    await theme.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: SettingsScreen(
          theme: theme,
          staffId: 'STF001',
          staffName: 'KOFI MENSAH',
          appInfo: testAppInfo.forCreditUnion(
            name: 'Tarkwa Credit Union',
            backendBaseUrl: testBaseUrl,
          ),
          onSignOut: () {},
        ),
      ),
    );

    final row = find.byKey(const Key('settings.creditUnion'));
    await tester.ensureVisible(row);
    expect(tester.widget<Text>(row).data, 'Tarkwa Credit Union');
  });

  testWidgets('shows the role with the staff ID', (tester) async {
    await pumpSettings(tester, roleName: 'Manager');

    expect(find.text('Manager · Staff ID STF001'), findsOneWidget);
  });
}
