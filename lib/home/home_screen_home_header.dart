part of 'home_screen.dart';

/// The header band: greeting and name, with a role badge for a manager or
/// agent.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.greeting,
    required this.name,
    this.roleName,
  });

  final String greeting;
  final String name;
  final String? roleName;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;

    return BrandHeader(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: textTheme.bodyMedium?.copyWith(
              color: brand.onHeaderSubtle,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                displayName(name),
                key: const Key('home.staffName'),
                style: textTheme.titleLarge?.copyWith(
                  color: brand.onHeader,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              if (roleName != null)
                Container(
                  key: const Key('home.role'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: brand.mark,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    roleName!,
                    style: textTheme.labelMedium?.copyWith(
                      color: brand.onMark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
