part of 'login_screen.dart';

/// The yellow (dark: black) header of the sign-in screen. With a message,
/// "Cash Client / Sign in" slides up and out and the message slides up into
/// its place; when the message goes, they slide back (Ben, 29 Dec 2026). The
/// band keeps its height, so the form and the Sign in button never move. A
/// message longer than the band makes it taller.
class _LoginHeader extends StatelessWidget {
  const _LoginHeader({
    required this.creditUnion,
    required this.message,
    required this.messageIsError,
    required this.messageShown,
    required this.onCloseMessage,
  });

  static const slide = Duration(milliseconds: 320);
  static const _curve = Curves.easeOutCubic;

  final String creditUnion;

  /// The latest message, kept while it slides out.
  final String? message;
  final bool messageIsError;
  final bool messageShown;
  final VoidCallback onCloseMessage;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return BrandHeader(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: ClipRect(
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            _sliding(
              shown: !messageShown,
              hiddenOffset: const Offset(0, -1),
              child: _Brand(creditUnion: creditUnion),
            ),
            if (message != null)
              _sliding(
                shown: messageShown,
                hiddenOffset: const Offset(0, 1),
                child: _HeaderMessage(
                  message: message,
                  isError: messageIsError,
                  onTap: onCloseMessage,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Slides [child] in (shown) or out towards [hiddenOffset], fading it,
  /// and keeps it from taps and screen readers while it's away.
  Widget _sliding({
    required bool shown,
    required Offset hiddenOffset,
    required Widget child,
  }) {
    return IgnorePointer(
      ignoring: !shown,
      child: ExcludeSemantics(
        excluding: !shown,
        child: AnimatedSlide(
          offset: shown ? Offset.zero : hiddenOffset,
          duration: slide,
          curve: _curve,
          child: AnimatedOpacity(
            opacity: shown ? 1 : 0,
            duration: slide,
            curve: _curve,
            child: child,
          ),
        ),
      ),
    );
  }
}
