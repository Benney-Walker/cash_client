import 'package:flutter/material.dart';

import '../theme/app_brand.dart';
import 'brand_header.dart';

/// The header of a screen opened from another one: back button and title in
/// the band, with an optional [subtitle] and anything else the screen puts
/// [below] them (the member, a search box, counts, a total).
///
/// With [showBack] false it is the header of a tab (History, Settings).
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.titleKey,
    this.subtitle,
    this.below,
    this.showBack = true,
    this.onBack,
  });

  final String title;

  /// Key on the title, for tests.
  final Key? titleKey;
  final String? subtitle;
  final Widget? below;
  final bool showBack;

  /// Defaults to closing the screen.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    final titleStyle = textTheme.titleLarge?.copyWith(
      color: brand.onHeader,
      fontWeight: FontWeight.w800,
      fontSize: showBack ? 20 : 22,
    );
    final subtitleText = subtitle;
    final belowWidget = below;
    return BrandHeader(
      padding: EdgeInsets.fromLTRB(
        showBack ? 8 : 24,
        showBack ? 8 : 16,
        showBack ? 8 : 24,
        belowWidget == null && subtitleText == null ? 10 : 18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (showBack)
                IconButton(
                  tooltip: 'Back',
                  onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_ios_new, size: 22),
                ),
              if (showBack) const SizedBox(width: 4),
              Expanded(child: Text(title, key: titleKey, style: titleStyle)),
            ],
          ),
          if (subtitleText != null)
            Padding(
              padding: EdgeInsets.fromLTRB(showBack ? 16 : 0, 2, 0, 0),
              child: Text(
                subtitleText,
                style: textTheme.bodyMedium?.copyWith(
                  color: brand.onHeaderSubtle,
                ),
              ),
            ),
          if (belowWidget != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                showBack ? 16 : 0,
                12,
                showBack ? 16 : 0,
                0,
              ),
              child: belowWidget,
            ),
        ],
      ),
    );
  }
}
