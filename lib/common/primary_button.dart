import 'package:flutter/material.dart';

/// The main button of a screen: full colour, black in light mode and yellow
/// in dark mode (the theme's `primary`).
///
/// Keep to one per screen. Second actions use an [OutlinedButton] or a
/// [TextButton].
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding,
  });

  /// Null while busy or unavailable. The button is then dimmed and ignores
  /// presses.
  final VoidCallback? onPressed;
  final Widget child;

  /// Overrides the theme's side padding, for a button that shares a row
  /// with another.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        // A busy button (spinner inside) keeps its colour, just dimmed.
        disabledBackgroundColor: scheme.primary.withValues(alpha: 0.6),
        disabledForegroundColor: scheme.onPrimary,
        padding: padding,
      ),
      child: child,
    );
  }
}
