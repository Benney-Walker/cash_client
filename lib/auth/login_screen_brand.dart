part of 'login_screen.dart';

/// "Cash Client / Daily collections", "Sign in" and the credit union's name:
/// the header when there's no message.
class _Brand extends StatelessWidget {
  const _Brand({required this.creditUnion});

  final String creditUnion;

  @override
  Widget build(BuildContext context) {
    final brand = AppBrand.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const AppMark(),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cash Client',
                  style: textTheme.titleMedium?.copyWith(
                    color: brand.onHeader,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Daily collections',
                  style: textTheme.bodySmall?.copyWith(
                    color: brand.onHeaderSubtle,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 26),
        Text(
          'Sign in',
          style: textTheme.headlineMedium?.copyWith(
            color: brand.onHeader,
            fontWeight: FontWeight.w800,
            fontSize: 30,
          ),
        ),
        if (creditUnion.isNotEmpty) ...[
          const SizedBox(height: 8),
          // The credit union from the signed config.
          Text(
            creditUnion,
            key: const Key('login.creditUnion'),
            style: textTheme.bodyLarge?.copyWith(
              color: brand.onHeader,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ],
      ],
    );
  }
}
