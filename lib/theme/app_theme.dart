import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_brand.dart';
import 'app_colors.dart';
import 'app_status_colors.dart';

/// Light and dark [ThemeData] for the collector app, in the yellow, black
/// and white style chosen 2026-12-14 (project doc "Mobile Redesign — Screen
/// Choices").
///
/// The colour schemes are written out in full instead of using
/// `ColorScheme.fromSeed`, so the agreed palette is what ships.
///
/// Surface roles are used consistently in both modes:
/// `surface` is the page, `surfaceContainerLow` is a card or the bottom bar,
/// `surfaceContainer` is a quiet grey panel, `surfaceContainerHigh` a chip
/// on it, `outlineVariant` the hairline border and `outline` a text field's
/// edge. `primary` is the main
/// button: black in light mode, yellow in dark mode.
abstract final class AppTheme {
  /// Bundled (see pubspec.yaml) so every phone shows the same font.
  static const String fontFamily = 'Inter';

  // Field use: thumbs, gloves, a moving tricycle. Material's 48dp minimum is
  // the floor for anything tappable; main buttons are 52.
  static const double minTouchTarget = 48;
  static const double buttonHeight = 52;
  static const double cardRadius = 12;
  static const double controlRadius = 12;

  /// Side padding of every screen's content.
  static const double pagePadding = 24;

  /// The widest a full-screen form (sign in, setup, suspended) gets on a
  /// tablet.
  static const double formMaxWidth = 480;

  /// Padding that keeps a full-screen form at most [formMaxWidth] wide,
  /// centred, with [pagePadding] at the sides on a phone.
  ///
  /// Used in place of a centred `ConstrainedBox`: these forms sit in a
  /// `SliverFillRemaining`, which sizes them by their intrinsic height, and a
  /// `ConstrainedBox` measures that at the full screen width. On a wide
  /// screen the text then wraps less than it really does, the form is
  /// measured too short and it overflows instead of scrolling. Padding is
  /// measured at the width the form really gets.
  static EdgeInsets formBodyPadding(
    BuildContext context, {
    required double top,
    required double bottom,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    final centring = (width - formMaxWidth) / 2;
    final side = centring > 0 ? centring + pagePadding : pagePadding;
    // Ends above the phone's bottom bar rather than under it.
    final bottomBar = MediaQuery.paddingOf(context).bottom;
    return EdgeInsets.fromLTRB(side, top, side, bottom + bottomBar);
  }

  /// The phone's status bar and bottom (navigation) bar: no colour or shade
  /// of their own, so the app's colours show through them (Ben, 28 Dec
  /// 2026). [darkIcons] for a light colour behind them.
  static SystemUiOverlayStyle systemBars({required bool darkIcons}) {
    final icons = darkIcons ? Brightness.dark : Brightness.light;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData get light => _build(
        const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.lightAction,
          onPrimary: AppColors.lightOnAction,
          primaryContainer: AppColors.lightNote,
          onPrimaryContainer: AppColors.lightOnNote,
          secondary: AppColors.yellow,
          onSecondary: AppColors.black,
          secondaryContainer: AppColors.yellow,
          onSecondaryContainer: AppColors.black,
          error: AppColors.lightError,
          onError: AppColors.white,
          errorContainer: AppColors.lightErrorContainer,
          onErrorContainer: AppColors.lightError,
          surface: AppColors.lightPage,
          onSurface: AppColors.lightText,
          onSurfaceVariant: AppColors.lightTextSecondary,
          surfaceContainerLowest: AppColors.lightCard,
          surfaceContainerLow: AppColors.lightCard,
          surfaceContainer: AppColors.lightQuiet,
          surfaceContainerHigh: AppColors.lightQuietHigh,
          surfaceContainerHighest: AppColors.lightQuietHigh,
          outline: AppColors.lightFieldOutline,
          outlineVariant: AppColors.lightBorder,
          inverseSurface: AppColors.lightText,
          onInverseSurface: AppColors.lightPage,
          inversePrimary: AppColors.yellow,
          surfaceTint: Colors.transparent,
        ),
        AppStatusColors.light,
        AppBrand.light,
      );

  static ThemeData get dark => _build(
        const ColorScheme(
          brightness: Brightness.dark,
          primary: AppColors.darkAction,
          onPrimary: AppColors.darkOnAction,
          primaryContainer: AppColors.darkNote,
          onPrimaryContainer: AppColors.darkOnNote,
          secondary: AppColors.yellow,
          onSecondary: AppColors.black,
          secondaryContainer: AppColors.yellow,
          onSecondaryContainer: AppColors.black,
          error: AppColors.darkError,
          onError: AppColors.black,
          errorContainer: AppColors.darkErrorContainer,
          onErrorContainer: AppColors.darkError,
          surface: AppColors.darkPage,
          onSurface: AppColors.darkText,
          onSurfaceVariant: AppColors.darkTextSecondary,
          surfaceContainerLowest: AppColors.darkPage,
          surfaceContainerLow: AppColors.darkCard,
          surfaceContainer: AppColors.darkQuiet,
          surfaceContainerHigh: AppColors.darkQuietHigh,
          surfaceContainerHighest: AppColors.darkQuietHigh,
          outline: AppColors.darkFieldOutline,
          outlineVariant: AppColors.darkBorder,
          inverseSurface: AppColors.darkText,
          onInverseSurface: AppColors.darkPage,
          inversePrimary: AppColors.black,
          surfaceTint: Colors.transparent,
        ),
        AppStatusColors.dark,
        AppBrand.dark,
      );

  static ThemeData _build(
    ColorScheme scheme,
    AppStatusColors status,
    AppBrand brand,
  ) {
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(controlRadius),
    );
    const buttonMinimumSize = Size(64, buttonHeight);
    const buttonText = TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(controlRadius),
      borderSide: BorderSide(color: scheme.outline, width: 1.5),
    );
    final headerRule = brand.headerRule;

    return ThemeData(
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [status, brand],
      // Any screen still using an AppBar gets the header band.
      appBarTheme: AppBarTheme(
        backgroundColor: brand.header,
        foregroundColor: brand.onHeader,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: brand.onHeader,
        ),
        shape: headerRule == null
            ? null
            : Border(
                bottom: BorderSide(
                  color: headerRule,
                  width: AppBrand.headerRuleHeight,
                ),
              ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      // A button's text style replaces the ambient one rather than merging
      // with it, so the family has to be named here or the label would fall
      // back to the platform font.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonMinimumSize,
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMinimumSize,
          shape: controlShape,
          foregroundColor: scheme.onSurface,
          backgroundColor: scheme.surface,
          side: BorderSide(color: scheme.outlineVariant, width: 1.5),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(64, minTouchTarget),
          shape: controlShape,
          foregroundColor: scheme.onSurface,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      // Switches like Savings/Shares and System/Light/Dark: a grey track with
      // the chosen part in yellow.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, minTouchTarget)),
          side: const WidgetStatePropertyAll(BorderSide.none),
          shape: WidgetStatePropertyAll(controlShape),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? AppColors.yellow
                : scheme.surfaceContainer,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? AppColors.black
                : scheme.onSurfaceVariant,
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      // Filter pills (History): the chosen one in the main-button colours.
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        side: BorderSide(color: scheme.outlineVariant, width: 1.5),
        shape: const StadiumBorder(),
        showCheckmark: false,
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          color: scheme.onPrimary,
        ),
      ),
      // Home / History / Settings: a yellow pill behind the active icon.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.yellow,
        elevation: 0,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.black
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
