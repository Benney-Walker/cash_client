part of 'sync_platform.dart';

class WorkmanagerScheduler implements BackgroundScheduler {
  const WorkmanagerScheduler();

  static final _online = Constraints(networkType: NetworkType.connected);

  @override
  Future<void> ensurePeriodic() => Workmanager().registerPeriodicTask(
        _periodicName,
        backgroundSyncTask,
        frequency: const Duration(minutes: 15),
        constraints: _online,
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );

  @override
  Future<void> scheduleOnce(String idempotencyKey, Duration delay) =>
      Workmanager().registerOneOffTask(
        'payment-due-$idempotencyKey',
        backgroundSyncTask,
        initialDelay: delay,
        constraints: _online,
        existingWorkPolicy: ExistingWorkPolicy.keep,
      );
}
