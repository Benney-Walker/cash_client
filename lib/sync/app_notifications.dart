part of 'sync_platform.dart';

/// The notification side of the app: refused-payment notifications and
/// what happens when one is tapped.
abstract interface class AppNotifications implements RefusalNotifier {
  /// Asks for Android 13's notification permission. Called when the first
  /// payment is saved on the phone, which is when it starts to matter.
  Future<void> requestPermission();
}
