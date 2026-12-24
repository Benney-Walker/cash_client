part of 'submit_day_screen.dart';

/// The check before submitting, as a filled note: green when nothing is
/// waiting, soft yellow while payments wait on the phone, red when one was
/// refused (tappable, opens the Outbox). Icon and words, never colour
/// alone.
class _Check extends StatelessWidget {
  const _Check.ok({super.key, required this.text})
      : _kind = _CheckKind.ok,
        onTap = null;
  const _Check.wait({super.key, required this.text})
      : _kind = _CheckKind.wait,
        onTap = null;
  const _Check.blocked({super.key, required this.text, this.onTap})
      : _kind = _CheckKind.blocked;

  final String text;
  final VoidCallback? onTap;
  final _CheckKind _kind;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    final brand = AppBrand.of(context);
    final (icon, foreground, background) = switch (_kind) {
      _CheckKind.ok => (
          Icons.check_circle_outline,
          status.success,
          status.successContainer,
        ),
      _CheckKind.wait => (Icons.schedule, brand.onNote, brand.note),
      _CheckKind.blocked => (
          Icons.block,
          status.danger,
          status.dangerContainer,
        ),
    };
    final tap = onTap;
    final radius = BorderRadius.circular(AppTheme.cardRadius);
    return Material(
      color: background,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: tap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTheme.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 20, color: foreground),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                  ),
                ),
                if (tap != null) Icon(Icons.chevron_right, color: foreground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
