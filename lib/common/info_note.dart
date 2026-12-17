import 'package:flutter/material.dart';

import '../theme/app_brand.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';

/// A soft yellow note with an icon: the setup warning, payments waiting on
/// the phone, the time left to correct. With [danger] it is red instead.
class InfoNote extends StatelessWidget {
  const InfoNote({
    super.key,
    required this.icon,
    required this.message,
    this.danger = false,
    this.onTap,
  });

  final IconData icon;
  final String message;
  final bool danger;

  /// Makes the note tappable, with a chevron.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final status = AppStatusColors.of(context);
    final background = danger ? status.dangerContainer : brand.note;
    final foreground = danger ? status.danger : brand.onNote;
    final radius = BorderRadius.circular(AppTheme.cardRadius);
    final tap = onTap;
    return Material(
      color: background,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: tap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: foreground),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                ),
              ),
              if (tap != null) ...[
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, size: 20, color: foreground),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
