part of 'submit_day_screen.dart';

/// The header band: back and "Submit today", with today's total or the
/// waiting submission under it.
class _Header extends StatelessWidget {
  const _Header({this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ScreenHeader(
      title: 'Submit today',
      titleKey: const Key('submit.title'),
      below: child,
    );
  }
}
