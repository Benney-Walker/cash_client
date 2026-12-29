part of 'settings_screen.dart';

/// One row: its icon on a small yellow tile, a label, and a value at the
/// end; tappable when [onTap] is given, with a chevron.
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.valueKey,
    this.valueColor,
    this.onTap,
  });

  static const _tileSize = 32.0;
  static const _tileRadius = 9.0;

  final IconData icon;
  final String label;
  final String? value;
  final Key? valueKey;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final value = this.value;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppTheme.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: _tileSize,
                height: _tileSize,
                decoration: BoxDecoration(
                  color: AppColors.yellow,
                  borderRadius: BorderRadius.circular(_tileRadius),
                ),
                child: Icon(icon, size: 18, color: AppColors.black),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodyLarge?.copyWith(fontSize: 15),
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    value,
                    key: valueKey,
                    textAlign: TextAlign.end,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      color: valueColor ?? scheme.onSurfaceVariant,
                      fontWeight:
                          valueColor == null ? FontWeight.w400 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (onTap != null) ...[
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
