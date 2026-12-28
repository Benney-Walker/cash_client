import 'package:cash_client/common/primary_button.dart';
import 'package:cash_client/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpButton(
    WidgetTester tester,
    VoidCallback? onPressed, {
    ThemeData? theme,
  }) =>
      tester.pumpWidget(
        MaterialApp(
          theme: theme ?? AppTheme.light,
          home: Scaffold(
            body: Center(
              child: PrimaryButton(
                onPressed: onPressed,
                child: const Text('Sign in'),
              ),
            ),
          ),
        ),
      );

  testWidgets('calls onPressed when tapped', (tester) async {
    var taps = 0;
    await pumpButton(tester, () => taps++);

    await tester.tap(find.text('Sign in'));

    expect(taps, 1);
  });

  testWidgets('is disabled while unavailable', (tester) async {
    await pumpButton(tester, null);

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.enabled, isFalse);
  });

  testWidgets('is at least 48dp tall', (tester) async {
    await pumpButton(tester, () {});

    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(AppTheme.minTouchTarget),
    );
  });

  testWidgets('is black in light mode and yellow in dark mode',
      (tester) async {
    for (final (theme, colour) in [
      (AppTheme.light, const Color(0xFF111111)),
      (AppTheme.dark, const Color(0xFFFFCC00)),
    ]) {
      await pumpButton(tester, () {}, theme: theme);
      await tester.pumpAndSettle();
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.style?.backgroundColor?.resolve(<WidgetState>{}), colour);
    }
  });
}
