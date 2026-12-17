part of 'fakes.dart';

/// Records the refused-payment notifications and permission requests.
class FakeNotifications implements AppNotifications {
  final shown = <List<OutboxPayment>>[];
  int permissionRequests = 0;

  @override
  Future<void> refused(List<OutboxPayment> payments) async {
    shown.add(List.of(payments));
  }

  @override
  Future<void> requestPermission() async {
    permissionRequests++;
  }
}
