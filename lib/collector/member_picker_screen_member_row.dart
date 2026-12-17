part of 'member_picker_screen.dart';

/// A member in the list: initials, name, one chip per account the app can
/// pay into, and a chevron. The account numbers also tell apart two
/// members with the same name.
class _MemberRow extends StatelessWidget {
  const _MemberRow({super.key, required this.member, required this.onTap});

  final CollectorMember member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.pagePadding,
          vertical: 10,
        ),
        child: Row(
          children: [
            InitialsAvatar(name: member.name),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final type in member.paymentTypes)
                        _AccountChip(
                          label: '${type.label} '
                              '${member.accountFor(type)!.accountNumber}',
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurface),
          ],
        ),
      ),
    );
  }
}
