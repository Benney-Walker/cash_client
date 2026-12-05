import 'package:flutter/material.dart';

import '../theme/app_status_colors.dart';

/// "Suspended", with an icon, never colour alone.
class SuspendedChip extends StatelessWidget {
  const SuspendedChip({super.key});

  static const _iconSize = 16.0;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: status.warningContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.pause_circle_outline,
                size: _iconSize,
                color: status.warning,
              ),
              const SizedBox(width: 4),
              Text(
                'Suspended',
                style: textTheme.labelMedium?.copyWith(
                  color: status.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
