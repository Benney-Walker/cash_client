import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';

part 'shield_illustration_shield_painter.dart';

/// The shield-and-lock picture at the top of the sign-in screen. The same
/// drawing as the desktop app's sign-in panel. Decorative only, so it's
/// hidden from screen readers.
class ShieldIllustration extends StatelessWidget {
  const ShieldIllustration({super.key, this.size = 112});

  final double size;

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _ShieldPainter(
            fill: gradients.illustration,
            glassFill: gradients.glassFill,
            glassBorder: gradients.glassBorder,
          ),
        ),
      ),
    );
  }
}
