part of 'submit_day_screen.dart';

class _Header extends StatelessWidget {
  const _Header({this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final gradients = AppGradients.of(context);
    final textTheme = Theme.of(context).textTheme;
    return WashHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              BackButton(color: gradients.panelText),
              const SizedBox(width: 4),
              Text(
                'Submit today',
                key: const Key('submit.title'),
                style: textTheme.titleLarge?.copyWith(
                  color: gradients.panelText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (child != null) ...[const SizedBox(height: 12), child!],
        ],
      ),
    );
  }
}
