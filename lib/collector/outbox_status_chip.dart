part of 'payment_saved_screen.dart';

/// A payment's state on the phone, as an icon and a label, never colour
/// alone: "Can correct · 4:12" in its 5 minutes, "Sends when online" after,
/// "Refused" once the server turned it down, "Sent" once it has it.
class OutboxStatusChip extends StatelessWidget {
  const OutboxStatusChip({super.key, required this.payment, required this.now})
      : _sent = false;

  const OutboxStatusChip.sent({super.key})
      : payment = null,
        now = null,
        _sent = true;

  final OutboxPayment? payment;
  final DateTime? now;
  final bool _sent;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    final payment = this.payment;
    final IconData icon;
    final String label;
    final Color fg;
    final Color bg;
    if (_sent || payment == null) {
      icon = Icons.cloud_done_outlined;
      label = 'Sent';
      fg = status.success;
      bg = status.successContainer;
    } else if (payment.isRefused) {
      icon = Icons.block;
      label = 'Refused';
      fg = status.danger;
      bg = status.dangerContainer;
    } else {
      final at = now ?? DateTime.now();
      icon = payment.isCorrectable(at)
          ? Icons.schedule
          : Icons.cloud_upload_outlined;
      label = outboxStatusLabel(payment.timeLeft(at));
      fg = status.warning;
      bg = status.warningContainer;
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Text(
              label,
              key: const Key('saved.status'),
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
