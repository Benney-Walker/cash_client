import 'package:flutter/material.dart';

import '../theme/app_brand.dart';
import 'names.dart';

/// A person's initials in a circle. In a header it uses the mark colours
/// (black on yellow, yellow on black); in a list, the quiet grey.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 40,
    this.onHeader = false,
  });

  final String name;
  final double size;
  final bool onHeader;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: onHeader ? brand.mark : scheme.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: Text(
          initials(name),
          style: TextStyle(
            color: onHeader ? brand.onMark : scheme.onSurface,
            fontWeight: onHeader ? FontWeight.w800 : FontWeight.w600,
            fontSize: size * 0.35,
          ),
        ),
      ),
    );
  }
}
