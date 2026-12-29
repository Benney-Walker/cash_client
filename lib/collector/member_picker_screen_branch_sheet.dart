part of 'member_picker_screen.dart';

/// What the branch chip opens (design A/C, Ben, 29 Dec 2026): every branch,
/// the manager's own first and marked "your branch", the current one
/// selected. Choosing one closes it with that branch.
class _BranchSheet extends StatelessWidget {
  const _BranchSheet({
    required this.branches,
    required this.own,
    required this.current,
  });

  final List<Branch> branches;
  final Branch? own;
  final Branch? current;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final own = this.own;
    final ordered = [
      ?own,
      for (final branch in branches)
        if (branch != own) branch,
    ];
    // Scrolls when there are many branches or the text is large.
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                'Branch',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final branch in ordered)
              ListTile(
                key: Key('picker.branch.${branch.id}'),
                minVerticalPadding: 10,
                leading: Icon(
                  branch == current
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: branch == current
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
                ),
                title: Text(
                  branch.name,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: branch == own
                    ? Text(
                        'your branch',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(branch),
              ),
          ],
        ),
      ),
    );
  }
}
