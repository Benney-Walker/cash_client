import 'dart:async';
import 'dart:convert';

import 'package:cash_client/app_services.dart';
import 'package:cash_client/auth/auth_api.dart';
import 'package:cash_client/auth/auth_session.dart';
import 'package:cash_client/auth/device_id.dart';
import 'package:cash_client/auth/session_store.dart';
import 'package:cash_client/collector/collector_api.dart';
import 'package:cash_client/collector/collector_models.dart';
import 'package:cash_client/collector/member_cache.dart';
import 'package:cash_client/collector/member_directory.dart';
import 'package:cash_client/common/money.dart';
import 'package:cash_client/home/today.dart';
import 'package:cash_client/location/location_platform.dart';
import 'package:cash_client/location/location_point.dart';
import 'package:cash_client/location/location_store.dart';
import 'package:cash_client/location/location_sync.dart';
import 'package:cash_client/location/location_tracker.dart';
import 'package:cash_client/outbox/outbox.dart';
import 'package:cash_client/outbox/outbox_store.dart';
import 'package:cash_client/settings/app_info.dart';
import 'package:cash_client/settings/theme_mode_store.dart';
import 'package:cash_client/submission/day_closure.dart';
import 'package:cash_client/sync/payment_sync.dart';
import 'package:cash_client/sync/server_keep_alive.dart';
import 'package:cash_client/sync/sync_platform.dart';
import 'package:cash_client/sync/sync_scheduler.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

part 'fake_refresh_api.dart';
part 'memory_theme_mode_store.dart';
part 'memory_member_cache.dart';
part 'session_with_device.dart';
part 'fake_device_id.dart';
part 'fake_collector_backend.dart';
part 'memory_outbox_store.dart';
part 'fakes_row.dart';
part 'memory_submitted_day_store.dart';
part 'fake_notifications.dart';
part 'fake_connectivity.dart';
part 'fake_background_scheduler.dart';
part 'memory_location_store.dart';
part 'fake_location_platform.dart';
part 'memory_day_summary_store.dart';

/// In-memory [SessionStore] for tests.
class MemorySessionStore implements SessionStore {
  MemorySessionStore([this.session]);

  AuthSession? session;
  int saves = 0;

  @override
  Future<AuthSession?> read() async => session;

  @override
  Future<void> save(AuthSession session) async {
    saves++;
    this.session = session;
  }

  @override
  Future<void> clear() async => session = null;
}

const testBaseUrl = 'https://api.example.test';

const testAppInfo = AppInfo(
  version: '1.0.0',
  buildNumber: '1',
  apiBaseUrl: testBaseUrl,
);

/// A login response body in the backend's shape.
String loginBody({List<String> roles = const ['COLLECTOR']}) => jsonEncode({
      'staffName': 'KOFI MENSAH',
      'roles': roles,
      'authToken': 'access-token',
      'refreshToken': 'refresh-token',
    });

/// The backend's standard error body. A validation failure ([fieldErrors])
/// has no `code`, and its `message` is a map of field to message (backend
/// error body, 22 Dec 2026).
String errorBody(int status, String message,
        {Map<String, String>? fieldErrors, String? code}) =>
    jsonEncode({
      'timestamp': '2026-11-07T17:00:00Z',
      'status': status,
      'error': 'Error',
      'message': fieldErrors ?? message,
      'path': '/api/v1/auth/collector/login',
      'code': ?code,
    });

/// An [AuthApi] whose login endpoint always answers with [status] and
/// [body]. [requests] collects what the app sent.
AuthApi fakeAuthApi(
  int status,
  String body, {
  List<http.Request>? requests,
}) {
  return AuthApi(
    baseUrl: testBaseUrl,
    client: MockClient((request) async {
      requests?.add(request);
      return http.Response(body, status,
          headers: {'content-type': 'application/json'});
    }),
  );
}

const collectorSession = AuthSession(
  staffId: 'STF001',
  staffName: 'KOFI MENSAH',
  roles: ['COLLECTOR'],
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
);

const managerSession = AuthSession(
  staffId: 'STF010',
  staffName: 'ESI ASANTE',
  roles: ['MANAGER'],
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
);

const agentSession = AuthSession(
  staffId: 'STF020',
  staffName: 'YAW DARKO',
  roles: ['AGENT'],
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
);

const tarkwaBranch = Branch(id: 'b-tarkwa', name: 'Tarkwa');
const takoradiBranch = Branch(id: 'b-takoradi', name: 'Takoradi');

const amaOwusu = CollectorMember(
  name: 'Ama Owusu',
  accounts: [
    MemberAccount(accountNumber: '1002345678', type: PaymentType.savings),
    MemberAccount(accountNumber: '3002345678', type: PaymentType.shares),
  ],
);

const yawBoateng = CollectorMember(
  name: 'Yaw Boateng',
  accounts: [
    MemberAccount(accountNumber: '1002349911', type: PaymentType.savings),
  ],
);

/// A members response in the backend's shape.
String membersBody(List<CollectorMember> members) => jsonEncode([
      for (final m in members)
        {
          'memberName': m.name,
          'accounts': [
            for (final a in m.accounts)
              {'accountNumber': a.accountNumber, 'accountType': a.type.wireName},
          ],
        },
    ]);

/// A payment response in the backend's shape: saved PENDING at 10:00 with
/// a window until 10:10.
String paymentBody({
  required String idempotencyKey,
  String type = 'SAVINGS',
  String accountNumber = '1002345678',
  num amount = 50.0,
  String status = 'COMPLETED',
}) =>
    jsonEncode({
      'transactionId': '6f1c1a2e-0000-4000-8000-000000000001',
      'idempotencyKey': idempotencyKey,
      'type': type,
      'accountNumber': accountNumber,
      'memberName': 'Ama Owusu',
      'amount': amount,
      'status': status,
      'failureReason': null,
      'createdAt': '2026-11-15T10:00:00',
      'updatedAt': '2026-11-15T10:00:00',
      'receivedAt': '2026-11-15T10:05:30',
      'postedAt': '2026-11-15T10:05:30',
    });

/// A day summary from `GET /api/v1/collectors/me/payments`, with [payments]
/// payment bodies listed.
String daySummaryBody({
  num savingsTotal = 1040.0,
  num sharesTotal = 200.0,
  int count = 18,
  int payments = 0,
}) =>
    jsonEncode({
      'date': '2026-11-15',
      'count': count,
      'savingsTotal': savingsTotal,
      'sharesTotal': sharesTotal,
      'total': savingsTotal + sharesTotal,
      'payments': [
        for (var i = 0; i < payments; i++)
          jsonDecode(paymentBody(idempotencyKey: 'day-$i')),
      ],
    });

/// A submission from `/api/v1/collectors/me/submissions`.
Map<String, Object?> submissionJson({
  String status = 'SUBMITTED',
  num expectedAmount = 1240.0,
  int paymentCount = 18,
  int failedCount = 0,
}) =>
    {
      'submissionId': '9a1c1a2e-0000-4000-8000-000000000009',
      'collectorStaffId': 'STF001',
      'collectorName': 'Kofi Mensah',
      'branchName': 'Tarkwa',
      'status': status,
      'submittedAt': '2026-11-15T17:42:00',
      'paymentCount': paymentCount,
      'expectedAmount': expectedAmount,
      'failedCount': failedCount,
      'failedAmount': 0.0,
      'countedAmount': null,
      'shortageAmount': null,
      'overageAmount': null,
      'approvedByStaffId': null,
      'approvedAt': null,
      'payments': null,
    };

/// A page of submissions, newest first, as Spring's PagedModel sends it.
String submissionsPage([List<Map<String, Object?>> content = const []]) =>
    jsonEncode({
      'content': content,
      'page': {
        'size': 1,
        'number': 0,
        'totalElements': content.length,
        'totalPages': content.isEmpty ? 0 : 1,
      },
    });

/// An outbox payment recorded by STF001 at [createdAt].
OutboxPayment queuedPayment({
  String key = 'key-1',
  String staffId = 'STF001',
  required DateTime createdAt,
  String memberName = 'Ama Owusu',
  String accountNumber = '1002345678',
  PaymentType type = PaymentType.savings,
  int pesewas = 5000,
  String? refusalReason,
}) =>
    OutboxPayment(
      idempotencyKey: key,
      staffId: staffId,
      memberName: memberName,
      accountNumber: accountNumber,
      type: type,
      amount: Cedis.pesewas(pesewas),
      createdAt: createdAt.toUtc(),
      refusalReason: refusalReason,
      refusedAt: refusalReason == null ? null : createdAt.toUtc(),
    );

/// Services for app-level tests. [staffId] is who the outbox belongs to;
/// app-level tests pass the session manager's.
AppServices testServices({
  FakeCollectorBackend? backend,
  MemoryMemberCache? cache,
  MemoryOutboxStore? outboxStore,
  FakeNotifications? notifications,
  FakeConnectivity? connectivity,
  FakeBackgroundScheduler? background,
  String? Function()? staffId,
  DateTime Function()? now,
  MemorySubmittedDayStore? dayStore,
  FakeLocationPlatform? locationPlatform,
  MemoryLocationStore? locationStore,
  MemoryDaySummaryStore? daySummaryStore,
  ServerKeepAlive? keepAlive,
}) {
  final collector = backend ?? FakeCollectorBackend.working();
  final points = locationStore ?? MemoryLocationStore();
  final store = outboxStore ?? MemoryOutboxStore();
  final who = staffId ?? () => collectorSession.staffId;
  final notify = notifications ?? FakeNotifications();
  final outbox = Outbox(store: store, staffId: who, now: now);
  final today = TodayController(
    api: collector.api,
    outbox: outbox,
    store: daySummaryStore ?? MemoryDaySummaryStore(),
    staffId: who,
    now: now,
  );
  return AppServices(
    collectorApi: collector.api,
    members: MemberDirectory(
      api: collector.api,
      cache: cache ?? MemoryMemberCache(),
      now: () => DateTime(2026, 11, 15, 8, 12),
    ),
    outbox: outbox,
    sync: SyncScheduler(
      sync: PaymentSync(
        store: store,
        api: collector.api,
        staffId: who,
        notifier: notify,
        locations: LocationSync(store: points, api: collector.api, now: now),
        now: now,
      ),
      outbox: outbox,
      connectivity: connectivity ?? FakeConnectivity(),
      background: background ?? FakeBackgroundScheduler(),
      notifications: notify,
    )..onSynced = today.synced,
    dayClosure: DayClosure(
      store: dayStore ?? MemorySubmittedDayStore(),
      staffId: who,
      now: now,
    ),
    location: LocationTracker(
      platform: locationPlatform ?? FakeLocationPlatform(),
      store: points,
      staffId: who,
      now: now,
    ),
    today: today,
    keepAlive: keepAlive,
  );
}
