import 'package:flutter/material.dart';

import '../theme/app_brand.dart';
import '../theme/app_status_colors.dart';

/// A message on the setup screen: an error, or a notice (payments kept
/// after a release): red for errors, the soft yellow note otherwise.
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
    final brand = AppBrand.of(context);
    final foreground = isError ? status.danger : brand.onNote;
    final background = isError ? status.dangerContainer : brand.note;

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
