part of 'payment_row.dart';

/// Where a payment the server has stands: icon and word, never colour
/// alone.
class ServerStatusChip extends StatelessWidget {
  const ServerStatusChip({super.key, required this.state});

  final RecentState state;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    final (IconData icon, String label, Color fg, Color bg) = switch (state) {
      RecentState.completed => (
          Icons.check_circle_outline,
          'Completed',
          status.success,
          status.successContainer,
        ),
      RecentState.failed => (
          Icons.cancel_outlined,
          'Failed',
          status.danger,
          status.dangerContainer,
        ),
      _ => (
          Icons.cloud_done_outlined,
          'Received',
          status.neutral,
          status.neutralContainer,
        ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 3),
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: fg, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
