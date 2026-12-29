part of 'member_picker_screen.dart';

/// Design A (Ben, 29 Dec 2026): a manager's branch, as a black pill under
/// the search, "🏦 Tarkwa branch ▾". Tapping it opens the branch list.
class _BranchChip extends StatelessWidget {
  const _BranchChip({required this.label, required this.onTap});

  static const _radius = 20.0;

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Material(
        color: brand.mark,
        borderRadius: BorderRadius.circular(_radius),
        child: InkWell(
          key: const Key('picker.branch'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(_radius),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 7, 8, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.account_balance_outlined,
                    size: 16, color: brand.onMark),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    key: const Key('picker.branchName'),
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      color: brand.onMark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(Icons.arrow_drop_down, size: 20, color: brand.onMark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
