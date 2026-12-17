import 'package:flutter/material.dart';

import '../theme/app_brand.dart';
import 'initials_avatar.dart';

/// The member in a screen's header (Record, Correct and Confirm payment):
/// initials, name and "Member".
class MemberHeaderLine extends StatelessWidget {
  const MemberHeaderLine({super.key, required this.name, this.nameKey});

  final String name;

  /// Key on the name, for tests.
  final Key? nameKey;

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
                key: nameKey,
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
