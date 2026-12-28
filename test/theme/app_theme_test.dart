import 'package:cash_client/theme/app_brand.dart';
import 'package:cash_client/theme/app_status_colors.dart';
import 'package:cash_client/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

// AA for normal-size text. Collectors read these screens outdoors, so every
// text pairing is held to the text standard, not the 3:1 allowed for large
// text.
const double minTextContrast = 4.5;
// AA for non-text UI such as input outlines.
const double minUiContrast = 3.0;

void main() {
  for (final entry in {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
  }.entries) {
    final mode = entry.key;
    final theme = entry.value;
    final s = theme.colorScheme;
    final status = theme.extension<AppStatusColors>();
    final brand = theme.extension<AppBrand>();

    group('$mode theme', () {
      test('has the expected brightness and status colours', () {
        expect(
          s.brightness,
          mode == 'light' ? Brightness.light : Brightness.dark,
        );
        expect(status, isNotNull);
        expect(brand, isNotNull);
      });

      final textPairs = <String, (Color, Color)>{
        'text on page': (s.onSurface, s.surface),
        'text on card': (s.onSurface, s.surfaceContainerLow),
        'secondary text on page': (s.onSurfaceVariant, s.surface),
        'secondary text on card': (s.onSurfaceVariant, s.surfaceContainerLow),
        'secondary text on raised': (s.onSurfaceVariant, s.surfaceContainerHigh),
        'secondary text on highest': (
          s.onSurfaceVariant,
          s.surfaceContainerHighest,
        ),
        'on primary': (s.onPrimary, s.primary),
        'on primary container': (s.onPrimaryContainer, s.primaryContainer),
        'primary on card': (s.primary, s.surfaceContainerLow),
        'on secondary': (s.onSecondary, s.secondary),
        'on secondary container': (
          s.onSecondaryContainer,
          s.secondaryContainer,
        ),
        'on error': (s.onError, s.error),
        'on error container': (s.onErrorContainer, s.errorContainer),
        'success chip': (status!.success, status.successContainer),
        'warning chip': (status.warning, status.warningContainer),
        'danger chip': (status.danger, status.dangerContainer),
        'neutral chip': (status.neutral, status.neutralContainer),
        'text on header': (brand!.onHeader, brand.header),
        'subtle text on header': (brand.onHeaderSubtle, brand.header),
        'app mark': (brand.onMark, brand.mark),
        'note text': (brand.onNote, brand.note),
        'hint text in a field': (s.onSurfaceVariant, s.surfaceContainerLow),
      };

      for (final pair in textPairs.entries) {
        test('${pair.key} meets $minTextContrast:1', () {
          final (fg, bg) = pair.value;
          expect(contrastRatio(fg, bg), greaterThanOrEqualTo(minTextContrast));
        });
      }

      test('input outline is visible on a card', () {
        expect(
          contrastRatio(s.outline, s.surfaceContainerLow),
          greaterThanOrEqualTo(minUiContrast),
        );
      });

      test('buttons meet the 48dp touch target', () {
        for (final style in [
          theme.filledButtonTheme.style,
          theme.outlinedButtonTheme.style,
          theme.textButtonTheme.style,
          theme.segmentedButtonTheme.style,
        ]) {
          final size = style!.minimumSize!.resolve(<WidgetState>{});
          expect(size!.height, greaterThanOrEqualTo(AppTheme.minTouchTarget));
        }
      });
    });
  }

  test('switching theme mode blends without errors', () {
    final end = AppBrand.light.lerp(AppBrand.dark, 1);
    expect(end.header, AppBrand.dark.header);
    expect(end.headerRule, AppBrand.dark.headerRule);
    expect(AppBrand.light.lerp(AppBrand.dark, 0).headerRule, isNull);
  });

  test('the theme uses the bundled Inter font', () {
    expect(AppTheme.light.textTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
    expect(AppTheme.dark.textTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
  });

  group("the phone's bars (Ben, 28 Dec 2026)", () {
    test('have no colour or shade of their own', () {
      for (final darkIcons in [true, false]) {
        final style = AppTheme.systemBars(darkIcons: darkIcons);
        expect(style.statusBarColor, Colors.transparent);
        expect(style.systemNavigationBarColor, Colors.transparent);
        expect(style.systemNavigationBarDividerColor, Colors.transparent);
        expect(style.systemStatusBarContrastEnforced, isFalse);
        expect(style.systemNavigationBarContrastEnforced, isFalse);
      }
    });

    test('icons suit the colour behind them', () {
      final onLight = AppTheme.systemBars(darkIcons: true);
      expect(onLight.statusBarIconBrightness, Brightness.dark);
      expect(onLight.systemNavigationBarIconBrightness, Brightness.dark);
      final onDark = AppTheme.systemBars(darkIcons: false);
      expect(onDark.statusBarIconBrightness, Brightness.light);
      expect(onDark.systemNavigationBarIconBrightness, Brightness.light);
    });

    testWidgets('forms end above the bottom bar', (tester) async {
      late EdgeInsets padding;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(400, 800),
            padding: EdgeInsets.only(top: 24, bottom: 48),
          ),
          child: Builder(
            builder: (context) {
              padding = AppTheme.formBodyPadding(context, top: 8, bottom: 20);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(padding.bottom, 68);
      expect(padding.top, 8);
    });
  });
}
