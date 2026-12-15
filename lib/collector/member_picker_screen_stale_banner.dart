part of 'member_picker_screen.dart';

/// Shown when a refresh failed but the saved list is still there.
class _StaleBanner extends StatelessWidget {
  const _StaleBanner({required this.message, required this.savedAt});

  final String message;
  final DateTime savedAt;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    return Container(
      key: const Key('picker.stale'),
      width: double.infinity,
      color: brand.note,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.pagePadding,
        vertical: 10,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cloud_off_outlined, size: 18, color: brand.onNote),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$message Showing the list saved ${describeSavedAt(savedAt)}.',
              style: TextStyle(color: brand.onNote),
            ),
          ),
        ],
      ),
    );
  }
}
