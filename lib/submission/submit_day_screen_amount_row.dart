part of 'submit_day_screen.dart';

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.amount});

  final String label;
  final Cedis amount;

  @override
  Widget build(BuildContext context) =>
      _CountRow(label: label, value: amount.format());
}
