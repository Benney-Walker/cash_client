import 'package:cash_client/collector/collector_models.dart';
import 'package:cash_client/collector/record_payment_screen.dart';
import 'package:cash_client/common/money.dart';
import 'package:cash_client/location/location_point.dart';
import 'package:cash_client/location/location_store.dart';
import 'package:cash_client/outbox/outbox.dart';
import 'package:cash_client/outbox/outbox_store.dart';
import 'package:cash_client/storage/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../support/fakes.dart';

/// Saving a payment as the confirm screen does on a phone set up with a
/// setup code: a new database file, the payment's location point, then the
/// payment in the outbox. Real SQLite (through FFI), not the memory stores
/// the other tests use (Ben's phone, 28 Dec 2026: every save failed).
void main() {
  const staffId = '900102';
  const draft = PaymentDraft(
    member: amaOwusu,
    account:
        MemberAccount(accountNumber: '1002345678', type: PaymentType.savings),
    amount: Cedis.pesewas(500000),
  );
  final now = DateTime.utc(2026, 12, 28, 18, 2);
  var fileCount = 0;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Future<String> freshFileName() async {
    fileCount++;
    final name = 'cash_client_test_${DateTime.now().microsecondsSinceEpoch}_'
        '$fileCount.db';
    await deleteDatabase(p.join(await getDatabasesPath(), name));
    return name;
  }

  LocationPoint paymentPoint(String key) => LocationPoint(
        latitude: 5.3,
        longitude: -1.99,
        accuracyMeters: 12.5,
        batteryPercent: 61,
        trigger: LocationTrigger.payment,
        paymentKey: key,
        recordedAt: now,
      );

  Future<void> saveLikeThePhone(AppDatabase database, String key) async {
    await SqliteLocationStore(database).add(staffId, paymentPoint(key));
    final outbox = Outbox(
      store: SqliteOutboxStore(database),
      staffId: () => staffId,
      now: () => now,
    );
    await outbox.add(draft, idempotencyKey: key);
  }

  test('a new database takes the location point and the payment', () async {
    final database = AppDatabase(fileName: await freshFileName());

    await saveLikeThePhone(database, 'key-1');

    final payments = await SqliteOutboxStore(database).list(staffId);
    expect(payments.single.idempotencyKey, 'key-1');
    expect(payments.single.amount.pesewas, 500000);
    final points = await SqliteLocationStore(database).unsent(staffId);
    expect(points.single.paymentKey, 'key-1');
    await database.close();
  });

  test('the latest point is the newest one', () async {
    final database = AppDatabase(fileName: await freshFileName());
    final store = SqliteLocationStore(database);
    await store.add(staffId, paymentPoint('key-1'));
    await store.add(
      staffId,
      LocationPoint(
        latitude: 5.4,
        longitude: -1.9,
        accuracyMeters: 8,
        trigger: LocationTrigger.every5Min,
        recordedAt: now.add(const Duration(minutes: 5)),
      ),
    );

    final latest = await store.latest(staffId);

    expect(latest?.latitude, 5.4);
    expect(await store.latest('someone-else'), isNull);
    await database.close();
  });

  test('5-minute points stay on the phone, the latest 3 only (Ben, 30 Dec '
      '2026)', () async {
    final database = AppDatabase(fileName: await freshFileName());
    final store = SqliteLocationStore(database);
    await store.add(staffId, paymentPoint('key-1'));
    for (var i = 0; i < 5; i++) {
      await store.add(
        staffId,
        LocationPoint(
          latitude: 5.0 + i,
          longitude: -1.9,
          accuracyMeters: 8,
          trigger: LocationTrigger.every5Min,
          recordedAt: now.add(Duration(minutes: 5 * i)),
        ),
      );
    }

    final unsent = await store.unsent(staffId);
    expect(unsent.single.paymentKey, 'key-1');
    expect((await store.latest(staffId))?.latitude, 9.0);
    final db = await database.database;
    final tracked = await db.query(
      'location_points',
      columns: ['latitude'],
      where: 'point_trigger = ?',
      whereArgs: ['EVERY_5_MIN'],
      orderBy: 'latitude',
    );
    expect([for (final row in tracked) row['latitude']], [7.0, 8.0, 9.0]);
    await database.close();
  });

  test('the same key twice keeps one payment', () async {
    final database = AppDatabase(fileName: await freshFileName());

    await saveLikeThePhone(database, 'key-1');
    await saveLikeThePhone(database, 'key-1');

    expect(await SqliteOutboxStore(database).list(staffId), hasLength(1));
    await database.close();
  });

  test('closing a replaced runtime leaves the new one able to save',
      () async {
    final fileName = await freshFileName();
    final replaced = AppDatabase(fileName: fileName);
    final current = AppDatabase(fileName: fileName);
    await saveLikeThePhone(replaced, 'key-1');
    await saveLikeThePhone(current, 'key-2');

    await replaced.close();
    await saveLikeThePhone(current, 'key-3');

    expect(await SqliteOutboxStore(current).list(staffId), hasLength(3));
    await current.close();
  });
}
