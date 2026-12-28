import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../api/authenticated_client.dart';
import '../api/suspension_aware_client.dart';
import '../app_services.dart';
import '../auth/auth_api.dart';
import '../auth/refresh_lock.dart';
import '../auth/session_manager.dart';
import '../auth/session_store.dart';
import '../collector/collector_api.dart';
import '../collector/member_cache.dart';
import '../collector/member_directory.dart';
import '../home/today.dart';
import '../location/location_platform.dart';
import '../location/location_store.dart';
import '../location/location_sync.dart';
import '../location/location_tracker.dart';
import '../outbox/outbox.dart';
import '../outbox/outbox_store.dart';
import '../provisioning/credit_union_config.dart';
import '../provisioning/legacy_database.dart';
import '../settings/app_info.dart';
import '../storage/app_database.dart';
import '../submission/day_closure.dart';
import '../sync/payment_sync.dart';
import '../sync/server_keep_alive.dart';
import '../sync/sync_platform.dart';
import '../sync/sync_scheduler.dart';

/// Everything the signed-in app needs for one credit union: the session
/// against its backend and the services on its own database. Built when the
/// phone is ready for a credit union and closed when it moves to another
/// (or gets an updated config).
class CreditUnionRuntime {
  CreditUnionRuntime({
    required this.config,
    required this.sessions,
    required this.services,
    required this.appInfo,
    required this._database,
  });

  final CreditUnionConfig config;
  final SessionManager sessions;
  final AppServices services;

  /// The app's version with the credit union's name and backend.
  final AppInfo appInfo;

  final AppDatabase _database;

  /// Builds it for [config]: the credit union's backend for every call, and
  /// its own database, which takes over the pre-update one the first time.
  static Future<CreditUnionRuntime> start({
    required CreditUnionConfig config,
    required AppInfo appInfo,
    required AppNotifications notifications,
    required ValueNotifier<bool> openOutbox,
    required Future<void> Function() onServiceSuspended,
  }) async {
    await LegacyDatabase.adoptInto(config.databaseFileName);
    final database = AppDatabase(fileName: config.databaseFileName);
    final baseUrl = config.backendBaseUrl;
    // Any answer from the credit union's backend may say it's suspended
    // (company backend doc, Part 3.7): sign-in, refresh and every call.
    final backendClient = SuspensionAwareClient(
      http.Client(),
      onSuspended: () => onServiceSuspended().catchError(
        (Object error) => debugPrint('Suspension not applied: $error'),
      ),
    );
    final sessions = SessionManager(
      api: AuthApi(baseUrl: baseUrl, client: backendClient),
      store: SecureSessionStore(),
      // Shared with the background sync, so only one refreshes at a time.
      refreshLock: SqliteRefreshLock(database),
    )..restore();

    // Every protected call goes through the authenticated client, which
    // adds the collector's token and refreshes it when it expires.
    final collectorApi = CollectorApi(
      baseUrl: baseUrl,
      client: AuthenticatedClient(backendClient, sessions),
    );
    String? staffId() => sessions.session?.staffId;
    final outboxStore = SqliteOutboxStore(database);
    final outbox = Outbox(store: outboxStore, staffId: staffId);
    final locationStore = SqliteLocationStore(database);
    final location = LocationTracker(
      platform: DeviceLocationPlatform(),
      store: locationStore,
      staffId: staffId,
    );
    // Before the first frame, so a collector who has already allowed
    // location doesn't see the disclosure screen flash up.
    await location.checkAccess();

    final sync = SyncScheduler(
      sync: PaymentSync(
        store: outboxStore,
        api: collectorApi,
        staffId: staffId,
        notifier: notifications,
        locations: LocationSync(store: locationStore, api: collectorApi),
      ),
      outbox: outbox,
      connectivity: ConnectivityPlusWatcher(),
      background: const WorkmanagerScheduler(),
      notifications: notifications,
    );
    // Each 5-minute point goes to the backend straight away when online.
    location.onPoint = () => sync.syncNow().ignore();
    final today = TodayController(
      api: collectorApi,
      outbox: outbox,
      store: SqliteDaySummaryStore(database),
      staffId: staffId,
    );
    sync.onSynced = today.synced;

    final services = AppServices(
      collectorApi: collectorApi,
      members: MemberDirectory(
        api: collectorApi,
        cache: SqliteMemberCache(database),
      ),
      outbox: outbox,
      sync: sync,
      dayClosure: DayClosure(
        store: SqliteSubmittedDayStore(database),
        staffId: staffId,
      )..load(),
      location: location,
      today: today,
      keepAlive: ServerKeepAlive(baseUrl: baseUrl, client: backendClient),
      openOutboxRequest: openOutbox,
    );

    return CreditUnionRuntime(
      config: config,
      sessions: sessions,
      services: services,
      appInfo: appInfo.forCreditUnion(
        name: config.creditUnionName,
        backendBaseUrl: baseUrl,
        passwordResetUrl: config.passwordResetUrl,
      ),
      database: database,
    );
  }

  /// Payments on the phone for this credit union, any collector's, held,
  /// waiting or refused: what stays behind if the phone is released.
  Future<int> unsentPayments() => SqliteOutboxStore(_database).countAll();

  /// Stops its work and closes its database. The screens using it are gone
  /// by then.
  Future<void> close() async {
    services.sync.stop();
    services.keepAlive?.stop();
    services.location.dispose();
    services.today.dispose();
    await _database.close();
  }
}
