import 'package:flutter/material.dart';

import '../theme/app_brand.dart';

/// The "CC" tile: black with yellow letters in light mode, yellow with black
/// letters in dark mode.
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: brand.mark,
          borderRadius: BorderRadius.circular(size * 0.27),
        ),
        child: Text(
          'CC',
          style: TextStyle(
            color: brand.onMark,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.36,
          ),
        ),
      ),
    );
  }
}
