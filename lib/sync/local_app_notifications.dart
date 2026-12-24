part of 'sync_platform.dart';

/// Refused-payment notifications through flutter_local_notifications.
class LocalAppNotifications implements AppNotifications {
  LocalAppNotifications._(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const _channel = AndroidNotificationDetails(
    'refused_payments',
    'Refused payments',
    channelDescription:
        'Payments the server refused, to report to your admin.',
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.error,
  );

  // One notification at a time, replaced by the latest; the Outbox lists
  // every refused payment.
  static const _id = 1001;

  /// Sets the plugin up. [onOpenOutbox] runs when the collector taps a
  /// notification while the app is running; it isn't needed in the
  /// background sync.
  static Future<LocalAppNotifications> create({
    void Function()? onOpenOutbox,
  }) async {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: onOpenOutbox == null
          ? null
          : (response) {
              if (response.payload == outboxPayload) {
                onOpenOutbox();
              }
            },
    );
    return LocalAppNotifications._(plugin);
  }

  /// True when the app was started by tapping a refused-payment
  /// notification.
  Future<bool> launchedFromNotification() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    return (details?.didNotificationLaunchApp ?? false) &&
        details?.notificationResponse?.payload == outboxPayload;
  }

  @override
  Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  @override
  Future<void> refused(List<OutboxPayment> payments) async {
    if (payments.isEmpty) {
      return;
    }
    final String title;
    final String body;
    if (payments.length == 1) {
      final p = payments.single;
      title = 'Payment refused';
      body = '${p.amount.format()} for ${p.memberName} was refused. '
          'Report it to your admin. Open Outbox to see why.';
    } else {
      title = '${payments.length} payments refused';
      body = 'Report them to your admin. Open Outbox to see why.';
    }
    await _plugin.show(
      id: _id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(android: _channel),
      payload: outboxPayload,
    );
  }
}
