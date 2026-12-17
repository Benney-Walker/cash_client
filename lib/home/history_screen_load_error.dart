part of 'history_screen.dart';

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: status.dangerContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              Icon(Icons.cloud_off_outlined, color: status.danger, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  collectorErrorMessage(
                    error,
                    networkMessage:
                        "Couldn't load this day. Check your connection.",
                  ),
                  key: const Key('history.error'),
                  style: TextStyle(color: status.danger),
                ),
              ),
              TextButton(
                key: const Key('history.retry'),
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
