part of 'home_screen.dart';

/// Pull-to-refresh around [child] when there's something to refresh.
class _MaybeRefresh extends StatelessWidget {
  const _MaybeRefresh({required this.onRefresh, required this.child});

  final Future<void> Function()? onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final refresh = onRefresh;
    if (refresh == null) {
      return child;
    }
    return RefreshIndicator(onRefresh: refresh, child: child);
  }
}
