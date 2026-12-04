part of 'submit_day_screen.dart';

/// One line in the checks card. Statuses use an icon and words, never
/// colour alone.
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
    final (icon, color) = switch (_kind) {
      _CheckKind.ok => (Icons.check_circle_outline, status.success),
      _CheckKind.wait => (Icons.schedule, status.warning),
      _CheckKind.blocked => (Icons.block, status.danger),
    };
    final row = Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _kind == _CheckKind.ok ? null : color,
                  fontWeight:
                      _kind == _CheckKind.ok ? null : FontWeight.w600,
                ),
          ),
        ),
        if (onTap != null) Icon(Icons.chevron_right, color: color),
      ],
    );
    if (onTap == null) {
      return row;
    }
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: row,
      ),
    );
  }
}
