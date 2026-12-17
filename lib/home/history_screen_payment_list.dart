part of 'history_screen.dart';

class _PaymentList extends StatelessWidget {
  const _PaymentList({required this.payments, required this.now});

  final List<CollectorPayment> payments;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < payments.length; i++) ...[
          PaymentRow(
            key: Key('history.payment.$i'),
            payment: RecentPayment.fromServer(payments[i]),
            now: now,
            showFailureReason: true,
          ),
          const Divider(height: 1),
        ],
      ],
    );
  }
}
