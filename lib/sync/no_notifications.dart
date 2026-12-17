import '../outbox/outbox_store.dart';
import 'sync_platform.dart';

/// Stands in when the notifications plugin can't start, so a notification
/// problem never stops the app opening.
class NoNotifications implements AppNotifications {
  const NoNotifications();

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> refused(List<OutboxPayment> payments) async {}
}
