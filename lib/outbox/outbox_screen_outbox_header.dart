part of 'outbox_screen.dart';

class _OutboxHeader extends StatelessWidget {
  const _OutboxHeader();

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);
    final textTheme = Theme.of(context).textTheme;

    return WashHeader(
      child: Row(
        children: [
          BackButton(color: gradients.panelText),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Outbox',
                  key: const Key('outbox.title'),
                  style: textTheme.titleLarge?.copyWith(
                    color: gradients.panelText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "Payments the server doesn't have yet",
                  style: textTheme.bodyMedium
                      ?.copyWith(color: gradients.panelTextSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
