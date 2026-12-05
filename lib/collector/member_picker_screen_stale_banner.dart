part of 'member_picker_screen.dart';

/// Shown when a refresh failed but the saved list is still there.
class _StaleBanner extends StatelessWidget {
  const _StaleBanner({required this.message, required this.savedAt});

  final String message;
  final DateTime savedAt;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    return Container(
      key: const Key('picker.stale'),
      width: double.infinity,
      color: status.warningContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cloud_off_outlined, size: 18, color: status.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$message Showing the list saved ${describeSavedAt(savedAt)}.',
              style: TextStyle(color: status.warning),
            ),
          ),
        ],
      ),
    );
  }
}
