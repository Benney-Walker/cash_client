import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_brand.dart';
import '../theme/app_theme.dart';

/// The band across the top of every screen: yellow in light mode, black
/// with a thin yellow line under it in dark mode.
///
/// Its colour runs under the clear status bar, its content starts below it,
/// and it sets the status bar icons to suit the band.
class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(24, 16, 24, 24),
  });

  final Widget child;

  /// Space around [child], below the status bar.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final rule = brand.headerRule;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBars(darkIcons: brand.headerIconsDark),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: brand.header,
            child: Padding(
              padding: padding.copyWith(top: padding.top + topInset),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: brand.onHeader),
                child: IconTheme.merge(
                  data: IconThemeData(color: brand.onHeader),
                  child: child,
                ),
              ),
            ),
          ),
          if (rule != null)
            SizedBox(
              height: AppBrand.headerRuleHeight,
              child: ColoredBox(color: rule),
            ),
        ],
      ),
    );
  }
}
