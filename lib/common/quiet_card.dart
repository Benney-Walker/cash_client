import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A flat grey panel: today's collections, the confirm details, the
/// outbox cards.
class QuietCard extends StatelessWidget {
  const QuietCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: child,
    );
  }
}
