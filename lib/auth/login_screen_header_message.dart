part of 'login_screen.dart';

/// A message in the header band, in the place of "Cash Client / Sign in":
/// a round "!" for an error, "i" for a notice, then the message in the
/// header's own big text (Ben, 29 Dec 2026). Tapping it closes it.
class _HeaderMessage extends StatelessWidget {
  const _HeaderMessage({
    required this.message,
    required this.isError,
    required this.onTap,
  });

  static const _badgeSize = 40.0;

  final String message;
  final bool isError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    return Semantics(
      liveRegion: true,
      button: true,
      onTapHint: 'close the message',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: _badgeSize,
              height: _badgeSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: brand.mark,
                shape: BoxShape.circle,
              ),
              child: ExcludeSemantics(
                child: Text(
                  isError ? '!' : 'i',
                  style: TextStyle(
                    color: brand.onMark,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              key: Key(isError ? 'login.error' : 'login.notice'),
              style: TextStyle(
                color: brand.onHeader,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
