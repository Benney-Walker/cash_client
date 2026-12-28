part of 'home_screen.dart';

/// The line under "Turn on location to record": icon and words, never
/// colour alone.
class _LocationOff extends StatelessWidget {
  const _LocationOff();

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      key: const Key('home.locationOff'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.location_off_outlined, size: 16, color: status.danger),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            "Location is off. Payments can't be recorded.",
            style: textTheme.bodySmall?.copyWith(color: status.danger),
          ),
        ),
      ],
    );
  }
}
