part of 'location_disclosure_screen.dart';

/// One line of what happens, with its icon on a small yellow tile.
class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  static const _tileSize = 32.0;
  static const _tileRadius = 9.0;

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: _tileSize,
          height: _tileSize,
          decoration: BoxDecoration(
            color: AppColors.yellow,
            borderRadius: BorderRadius.circular(_tileRadius),
          ),
          child: Icon(icon, size: 18, color: AppColors.black),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                    height: 1.4,
                  ),
            ),
          ),
        ),
      ],
    );
  }
}
