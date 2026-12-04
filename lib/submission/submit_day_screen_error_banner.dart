part of 'submit_day_screen.dart';

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: status.dangerContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: status.danger, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                key: const Key('submit.error'),
                style: TextStyle(color: status.danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
