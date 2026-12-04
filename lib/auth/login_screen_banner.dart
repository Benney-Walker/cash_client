part of 'login_screen.dart';

/// A message above the button: an error after a failed sign-in, or a notice
/// when the backend ended the session. Solid tints, so they read the same on
/// any part of the wash.
class _Banner extends StatelessWidget {
  const _Banner.error({required this.message}) : _isError = true;
  const _Banner.notice({required this.message}) : _isError = false;

  final String message;
  final bool _isError;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    final foreground = _isError ? status.danger : status.warning;
    final background =
        _isError ? status.dangerContainer : status.warningContainer;

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                _isError ? Icons.error_outline : Icons.info_outline,
                color: foreground,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  key: Key(_isError ? 'login.error' : 'login.notice'),
                  style: TextStyle(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
