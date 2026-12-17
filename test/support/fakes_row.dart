part of 'fakes.dart';

class _Row {
  _Row(this.payment);

  OutboxPayment payment;
  DateTime? claimedUntil;
  bool notified = false;
}
