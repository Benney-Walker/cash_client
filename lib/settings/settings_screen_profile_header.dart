part of 'settings_screen.dart';

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.staffId, required this.staffName});

  final String staffId;
  final String staffName;

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);
    final textTheme = Theme.of(context).textTheme;

    return WashHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Settings',
              style: textTheme.titleLarge?.copyWith(
                color: gradients.panelText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          GlassCard(
            padding: const EdgeInsets.all(12),
            radius: 16,
            child: Row(
              children: [
                InitialsAvatar(name: staffName),
                const SizedBox(width: 12),
                Expanded(
                  // Everything on the glass uses panelText; see GlassCard.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName(staffName),
                        key: const Key('settings.staffName'),
                        style: textTheme.titleMedium?.copyWith(
                          color: gradients.panelText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Staff ID $staffId · Collector',
                        key: const Key('settings.staffId'),
                        style: textTheme.bodySmall
                            ?.copyWith(color: gradients.panelText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
