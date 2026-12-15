part of 'record_payment_screen.dart';

/// The member in the header: initials, name and "Member".
class _MemberLine extends StatelessWidget {
  const _MemberLine({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        InitialsAvatar(name: name, onHeader: true),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                key: const Key('record.memberName'),
                style: textTheme.titleMedium?.copyWith(
                  color: brand.onHeader,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Member',
                style: textTheme.bodySmall?.copyWith(
                  color: brand.onHeaderSubtle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
