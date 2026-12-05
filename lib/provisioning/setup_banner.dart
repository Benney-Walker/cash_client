import 'package:flutter/material.dart';

import '../theme/app_status_colors.dart';

/// A message on the setup screen: an error, or a notice (payments kept
/// after a release). Solid tints, so they read the same on any part of the
/// wash.
class SetupBanner extends StatelessWidget {
  const SetupBanner({
    super.key,
    required this.message,
    this.isError = true,
  });

  static const _iconSize = 20.0;

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    final foreground = isError ? status.danger : status.warning;
    final background =
        isError ? status.dangerContainer : status.warningContainer;

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isError ? Icons.error_outline : Icons.info_outline,
                color: foreground,
                size: _iconSize,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(message, style: TextStyle(color: foreground)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
