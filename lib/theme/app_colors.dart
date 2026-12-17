import 'package:flutter/material.dart';

/// The yellow, black and white palette (owner decision 2026-12-14, replacing
/// "Indigo Aurora"): yellow headers in light mode, black headers with a thin
/// yellow line in dark mode. The chosen screens and every value here are in
/// the project doc "Mobile Redesign — Screen Choices".
///
/// Widgets should read colours from `Theme.of(context)`, [AppStatusColors]
/// and `AppBrand` rather than from this class, so light and dark mode both
/// work. `test/theme/app_theme_test.dart` checks the text pairings for
/// contrast: collectors work outdoors in strong sunlight.
abstract final class AppColors {
  /// The brand yellow. It is the same in both modes.
  static const yellow = Color(0xFFFFCC00);
  static const black = Color(0xFF111111);
  static const white = Color(0xFFFFFFFF);

  // Light mode
  static const lightPage = white;
  static const lightCard = white;
  static const lightQuiet = Color(0xFFF5F5F5);
  static const lightQuietHigh = Color(0xFFF0F0F0);
  static const lightBorder = Color(0xFFE0E0E0);
  // Text field outlines: darker than the hairline border so a field stays
  // visible in sunlight (3:1 against white).
  static const lightFieldOutline = Color(0xFF949494);
  static const lightText = black;
  static const lightTextSecondary = Color(0xFF5C5C5C);
  static const lightHeader = yellow;
  static const lightOnHeader = black;
  static const lightOnHeaderSubtle = Color(0xFF3D3300);
  static const lightAction = black;
  static const lightOnAction = white;
  static const lightMark = black;
  static const lightOnMark = yellow;
  static const lightNote = Color(0xFFFFF5CC);
  static const lightOnNote = black;
  static const lightSuccess = Color(0xFF137333);
  static const lightSuccessContainer = Color(0xFFE6F4EA);
  // Amber dark enough for an icon or label on white and on the soft yellow.
  static const lightWarning = Color(0xFF7A5C00);
  static const lightError = Color(0xFFC5221F);
  static const lightErrorContainer = Color(0xFFFCE8E6);

  // Dark mode
  static const darkPage = Color(0xFF121212);
  static const darkHeader = Color(0xFF000000);
  static const darkCard = Color(0xFF1E1E1E);
  static const darkQuiet = Color(0xFF1E1E1E);
  static const darkQuietHigh = Color(0xFF2A2A2A);
  static const darkBorder = Color(0xFF3A3A3A);
  static const darkFieldOutline = Color(0xFF6E6E6E);
  static const darkText = white;
  static const darkTextSecondary = Color(0xFFB3B3B3);
  static const darkOnHeader = white;
  static const darkOnHeaderSubtle = Color(0xFFB3B3B3);
  static const darkAction = yellow;
  static const darkOnAction = black;
  static const darkMark = yellow;
  static const darkOnMark = black;
  static const darkNote = Color(0xFF2E2A12);
  static const darkOnNote = white;
  static const darkSuccess = Color(0xFF81C995);
  static const darkSuccessContainer = Color(0xFF10291A);
  static const darkWarning = yellow;
  static const darkError = Color(0xFFF28B82);
  static const darkErrorContainer = Color(0xFF2C1414);
}
