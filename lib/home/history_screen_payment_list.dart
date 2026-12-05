part of 'history_screen.dart';

class _PaymentList extends StatelessWidget {
  const _PaymentList({required this.payments, required this.now});

  final List<CollectorPayment> payments;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < payments.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 60),
            PaymentRow(
              key: Key('history.payment.$i'),
              payment: RecentPayment.fromServer(payments[i]),
              now: now,
              showFailureReason: true,
            ),
          ],
        ],
      ),
    );
  }
}
