part of 'home_screen.dart';

/// The wash across the top: greeting, name and today's total.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.greeting,
    required this.name,
    required this.today,
  });

  final String greeting;
  final String name;
  final TodayView today;

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);
    final textTheme = Theme.of(context).textTheme;

    return WashHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // On the open wash the lighter secondary tone is readable (at
          // least 5:1); on the glass card below it isn't, so the card uses
          // panelText throughout.
          Text(
            greeting,
            style: textTheme.bodyMedium
                ?.copyWith(color: gradients.panelTextSecondary),
          ),
          Text(
            displayName(name),
            key: const Key('home.staffName'),
            style: textTheme.titleLarge?.copyWith(
              color: gradients.panelText,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _TodayCard(today: today),
        ],
      ),
    );
  }
}
