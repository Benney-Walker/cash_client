import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';

import '../outbox/outbox_store.dart';
import 'payment_sync.dart';

part 'connectivity_watcher.dart';
part 'app_notifications.dart';
part 'workmanager_scheduler.dart';
part 'connectivity_plus_watcher.dart';
part 'local_app_notifications.dart';

/// Asks Android to run the sync while the app is closed.
abstract interface class BackgroundScheduler {
  /// A sync about every 15 minutes (Android's shortest interval) whenever
  /// there's a connection. Safe to call on every launch.
  Future<void> ensurePeriodic();

  /// A sync once [delay] has passed and there's a connection, for the
  /// payment [idempotencyKey] whose 5 minutes end then.
  Future<void> scheduleOnce(String idempotencyKey, Duration delay);
}

const backgroundSyncTask = 'payment-sync';
const _periodicName = 'payment-sync-periodic';

/// Payload on refused-payment notifications; tapping one opens the Outbox.
const outboxPayload = 'outbox';
