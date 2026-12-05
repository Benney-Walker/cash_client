part of 'outbox_screen.dart';

class _SectionLabel extends StatelessWidget {
  const _SectionLabel.refused({required this.count})
      : _refused = true;
  const _SectionLabel.waiting({required this.count})
      : _refused = false;

  final int count;
  final bool _refused;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    final color = _refused ? status.danger : status.warning;
    return Row(
      children: [
        Icon(_refused ? Icons.block : Icons.schedule, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            _refused
                ? 'Refused ($count) · report to your admin'
                : 'On this phone ($count)',
            key: Key(_refused ? 'outbox.refusedLabel' : 'outbox.waitingLabel'),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}
