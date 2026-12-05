part of 'payment_sync.dart';

/// Tells the collector that the backend refused payments, through a phone
/// notification, so they report it to the admin.
abstract interface class RefusalNotifier {
  /// [payments] were refused for the first time in this sync.
  Future<void> refused(List<OutboxPayment> payments);
}
