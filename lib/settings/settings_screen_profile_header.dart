part of 'settings_screen.dart';

/// The header band: the signed-in person's initials, name, role and staff
/// ID.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.staffId,
    required this.staffName,
    required this.roleName,
  });

  static const _avatarSize = 56.0;

  final String staffId;
  final String staffName;
  final String roleName;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    return BrandHeader(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InitialsAvatar(
                name: staffName,
                size: _avatarSize,
                onHeader: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName(staffName),
                      key: const Key('settings.staffName'),
                      style: textTheme.titleMedium?.copyWith(
                        color: brand.onHeader,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      '$roleName · Staff ID $staffId',
                      key: const Key('settings.staffId'),
                      style: textTheme.bodySmall?.copyWith(
                        color: brand.onHeaderSubtle,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
