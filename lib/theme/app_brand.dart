import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Brand colours Material's [ColorScheme] has no slot for: the header band,
/// the app mark and the soft yellow note.
///
/// Read it with `AppBrand.of(context)`. The light and dark instances are
/// registered on the matching [ThemeData].
@immutable
class AppBrand extends ThemeExtension<AppBrand> {
  const AppBrand({
    required this.header,
    required this.onHeader,
    required this.onHeaderSubtle,
    required this.headerRule,
    required this.mark,
    required this.onMark,
    required this.note,
    required this.onNote,
    required this.headerIconsDark,
  });

  /// The band across the top of every screen: yellow in light mode, black
  /// in dark mode.
  final Color header;
  final Color onHeader;
  final Color onHeaderSubtle;

  /// The thin yellow line under a black header. Null in light mode, where
  /// it would vanish into the yellow.
  final Color? headerRule;

  /// The "CC" tile, initials circles and round header buttons.
  final Color mark;
  final Color onMark;

  /// Soft yellow notes: warnings, waiting payments, the time left.
  final Color note;
  final Color onNote;

  /// Whether the status bar icons over the header should be dark.
  final bool headerIconsDark;

  static const double headerRuleHeight = 4;

  static const light = AppBrand(
    header: AppColors.lightHeader,
    onHeader: AppColors.lightOnHeader,
    onHeaderSubtle: AppColors.lightOnHeaderSubtle,
    headerRule: null,
    mark: AppColors.lightMark,
    onMark: AppColors.lightOnMark,
    note: AppColors.lightNote,
    onNote: AppColors.lightOnNote,
    headerIconsDark: true,
  );

  static const dark = AppBrand(
    header: AppColors.darkHeader,
    onHeader: AppColors.darkOnHeader,
    onHeaderSubtle: AppColors.darkOnHeaderSubtle,
    headerRule: AppColors.yellow,
    mark: AppColors.darkMark,
    onMark: AppColors.darkOnMark,
    note: AppColors.darkNote,
    onNote: AppColors.darkOnNote,
    headerIconsDark: false,
  );

  static AppBrand of(BuildContext context) =>
      Theme.of(context).extension<AppBrand>()!;

  @override
  AppBrand copyWith({
    Color? header,
    Color? onHeader,
    Color? onHeaderSubtle,
    Color? headerRule,
    Color? mark,
    Color? onMark,
    Color? note,
    Color? onNote,
    bool? headerIconsDark,
  }) {
    return AppBrand(
      header: header ?? this.header,
      onHeader: onHeader ?? this.onHeader,
      onHeaderSubtle: onHeaderSubtle ?? this.onHeaderSubtle,
      headerRule: headerRule ?? this.headerRule,
      mark: mark ?? this.mark,
      onMark: onMark ?? this.onMark,
      note: note ?? this.note,
      onNote: onNote ?? this.onNote,
      headerIconsDark: headerIconsDark ?? this.headerIconsDark,
    );
  }

  // Lets the colours animate smoothly when the app switches theme mode.
  @override
  AppBrand lerp(ThemeExtension<AppBrand>? other, double t) {
    if (other is! AppBrand) {
      return this;
    }
    return AppBrand(
      header: Color.lerp(header, other.header, t)!,
      onHeader: Color.lerp(onHeader, other.onHeader, t)!,
      onHeaderSubtle: Color.lerp(onHeaderSubtle, other.onHeaderSubtle, t)!,
      headerRule: t < 0.5 ? headerRule : other.headerRule,
      mark: Color.lerp(mark, other.mark, t)!,
      onMark: Color.lerp(onMark, other.onMark, t)!,
      note: Color.lerp(note, other.note, t)!,
      onNote: Color.lerp(onNote, other.onNote, t)!,
      headerIconsDark: t < 0.5 ? headerIconsDark : other.headerIconsDark,
    );
  }
}
