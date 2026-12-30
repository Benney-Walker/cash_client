import 'dart:async';

import 'package:cash_client/location/location_platform.dart';
import 'package:cash_client/location/location_point.dart';
import 'package:cash_client/location/location_tracker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late FakeLocationPlatform platform;
  late MemoryLocationStore store;
  late DateTime now;
  String? staffId;

  LocationTracker tracker() => LocationTracker(
        platform: platform,
        store: store,
        staffId: () => staffId,
        now: () => now,
      );

  setUp(() {
    platform = FakeLocationPlatform();
    store = MemoryLocationStore();
    now = DateTime.utc(2026, 11, 24, 9);
    staffId = 'STF001';
  });

  group('the point with each payment', () {
    test('takes a fresh reading under the payment key, with battery',
        () async {
      final location = tracker();
      await location.checkAccess();

      await location.paymentPoint('pay-1');

      final point = store.points.single;
      expect(point.trigger, LocationTrigger.payment);
      expect(point.paymentKey, 'pay-1');
      expect(point.latitude, FakeLocationPlatform.accraFix.latitude);
      expect(point.accuracyMeters, 12);
      expect(point.batteryPercent, 80);
      expect(point.recordedAt, now);
    });

    test("with a point from the last 5 minutes, doesn't wait for the reading",
        () async {
      final location = tracker();
      await location.checkAccess();
      await location.paymentPoint('pay-1');
      now = now.add(const Duration(minutes: 4));
      final reading = Completer<LocationFix>();
      platform.slowFix = reading;

      await location.paymentPoint('pay-2');
      expect(store.points, hasLength(1), reason: 'returned before the reading');

      reading.complete(FakeLocationPlatform.accraFix);
      await pumpEventQueue();
      expect(store.points.last.paymentKey, 'pay-2');
      expect(store.points.last.trigger, LocationTrigger.payment);
    });

    test('without a recent point, waits for the reading', () async {
      final location = tracker();
      await location.checkAccess();
      final reading = Completer<LocationFix>();
      platform.slowFix = reading;

      var done = false;
      final saving = location.paymentPoint('pay-1').then((_) => done = true);
      await pumpEventQueue();
      expect(done, isFalse);

      reading.complete(FakeLocationPlatform.accraFix);
      await saving;
      expect(store.points.single.paymentKey, 'pay-1');
    });

    test('no reading (indoors): a point from the last 5 minutes is enough, '
        'and the payment still gets its own point, copied from it', () async {
      final location = tracker();
      await location.checkAccess();
      await location.paymentPoint('pay-1');
      final tracked = store.points.single;
      platform.fix = null;
      now = now.add(const Duration(minutes: 4));

      await location.paymentPoint('pay-2');
      await pumpEventQueue();

      final copy = store.points.last;
      expect(store.points, hasLength(2));
      expect(copy.paymentKey, 'pay-2');
      expect(copy.trigger, LocationTrigger.payment);
      expect(copy.latitude, tracked.latitude);
      expect(copy.recordedAt, tracked.recordedAt);
    });

    test('no reading: the most recent point on the phone is preferred to '
        "the phone's last known position (Ben, 30 Dec 2026)", () async {
      final location = tracker();
      await location.checkAccess();
      await location.paymentPoint('pay-1');
      final recent = store.points.single;
      platform.fix = null;
      now = now.add(const Duration(minutes: 4));
      platform.lastKnown = LocationFix(
        latitude: 5.31,
        longitude: -1.98,
        accuracyMeters: 30,
        takenAt: now.subtract(const Duration(minutes: 1)),
      );

      await location.paymentPoint('pay-2');
      await pumpEventQueue();

      final point = store.points.last;
      expect(point.paymentKey, 'pay-2');
      expect(point.latitude, recent.latitude);
      expect(point.recordedAt, recent.recordedAt);
    });

    test('no reading and no recent point, but a recent last known position: '
        'saved with it', () async {
      final location = tracker();
      await location.checkAccess();
      platform.fix = null;
      platform.lastKnown = LocationFix(
        latitude: 5.31,
        longitude: -1.98,
        accuracyMeters: 30,
        takenAt: now.subtract(const Duration(minutes: 2)),
      );

      await location.paymentPoint('pay-1');

      expect(store.points.single.paymentKey, 'pay-1');
    });

    test('an old last known position is not used', () async {
      final location = tracker();
      await location.checkAccess();
      platform.fix = null;
      platform.lastKnown = LocationFix(
        latitude: 5.31,
        longitude: -1.98,
        accuracyMeters: 30,
        takenAt: now.subtract(const Duration(minutes: 6)),
      );

      await expectLater(
        location.paymentPoint('pay-1'),
        throwsA(same(LocationUnavailable.noFix)),
      );
    });

    test('no reading and nothing recent: not saved, and says why', () async {
      final location = tracker();
      await location.checkAccess();
      await location.paymentPoint('pay-1');
      platform.fix = null;
      now = now.add(const Duration(minutes: 6));

      await expectLater(
        location.paymentPoint('pay-2'),
        throwsA(same(LocationUnavailable.noFix)),
      );
      expect(LocationUnavailable.noFix.message,
          "Can't find your location. Step outside and try again.");
    });

    test('location off or not allowed: refused before any reading', () async {
      platform.accessNow = LocationAccess.serviceOff;
      final location = tracker();

      await expectLater(
        location.paymentPoint('pay-1'),
        throwsA(same(LocationUnavailable.off)),
      );
      expect(store.points, isEmpty);
    });

    test('a location turned back on is noticed at the payment', () async {
      platform.accessNow = LocationAccess.serviceOff;
      final location = tracker();
      await location.checkAccess();
      platform.accessNow = LocationAccess.ready;

      await location.paymentPoint('pay-1');

      expect(store.points, hasLength(1));
    });
  });

  group('every 5 minutes', () {
    test('tracks while wanted and allowed, and saves each reading', () async {
      final location = tracker();
      await location.checkAccess();
      var sent = 0;
      location.onPoint = () => sent++;

      location.track(true);
      expect(location.isTracking, isTrue);
      platform.activeTracking!.add(FakeLocationPlatform.accraFix);
      await pumpEventQueue();

      expect(store.points.single.trigger, LocationTrigger.every5Min);
      expect(store.points.single.paymentKey, isNull);
      expect(sent, 1);
    });

    group('accuracy (Ben, 30 Dec 2026)', () {
      const cellTower =
          LocationFix(latitude: 5.3, longitude: -1.98, accuracyMeters: 500);
      const gps =
          LocationFix(latitude: 5.3001, longitude: -1.9801, accuracyMeters: 8);

      test("a reading within 30 m is kept without asking for another",
          () async {
        final location = tracker();
        await location.checkAccess();
        location.track(true);

        platform.activeTracking!.add(FakeLocationPlatform.accraFix);
        await pumpEventQueue();

        expect(platform.currentFixCalls, 0);
        expect(store.points.single.accuracyMeters, 12);
      });

      test('a cell-tower reading is replaced by a fresh GPS one', () async {
        platform.queuedFixes.add(gps);
        final location = tracker();
        await location.checkAccess();
        location.track(true);

        platform.activeTracking!.add(cellTower);
        await pumpEventQueue();

        expect(platform.currentFixCalls, 1);
        expect(store.points.single.accuracyMeters, 8);
        expect(store.points.single.latitude, 5.3001);
      });

      test('keeps trying, up to 3 fresh readings, and keeps the best',
          () async {
        platform.queuedFixes.addAll([
          const LocationFix(latitude: 5.1, longitude: -1.9, accuracyMeters: 200),
          const LocationFix(latitude: 5.2, longitude: -1.9, accuracyMeters: 300),
          const LocationFix(latitude: 5.4, longitude: -1.9, accuracyMeters: 90),
        ]);
        final location = tracker();
        await location.checkAccess();
        location.track(true);

        platform.activeTracking!.add(cellTower);
        await pumpEventQueue();

        expect(platform.currentFixCalls, LocationTracker.maxImproveTries);
        expect(store.points.single.accuracyMeters, 90);
        expect(store.points.single.latitude, 5.4);
      });

      test('with no fresh reading (indoors) the poor one is still sent',
          () async {
        platform.fix = null;
        final location = tracker();
        await location.checkAccess();
        var sent = 0;
        location.onPoint = () => sent++;
        location.track(true);

        platform.activeTracking!.add(cellTower);
        await pumpEventQueue();

        expect(store.points.single.accuracyMeters, 500);
        expect(sent, 1);
      });
    });

    test('a reading that comes early is skipped', () async {
      final location = tracker();
      await location.checkAccess();
      location.track(true);
      final stream = platform.activeTracking!;

      stream.add(FakeLocationPlatform.accraFix);
      await pumpEventQueue();
      now = now.add(const Duration(minutes: 1));
      stream.add(FakeLocationPlatform.accraFix);
      await pumpEventQueue();
      now = now.add(const Duration(minutes: 4));
      stream.add(FakeLocationPlatform.accraFix);
      await pumpEventQueue();

      expect(store.points, hasLength(2));
    });

    test('stops when no longer wanted (submitted, signed out)', () async {
      final location = tracker();
      await location.checkAccess();
      location.track(true);
      final stream = platform.activeTracking!;

      location.track(false);

      expect(location.isTracking, isFalse);
      expect(stream.hasListener, isFalse);
    });

    test("doesn't start until location is allowed, then starts by itself",
        () async {
      platform
        ..accessNow = LocationAccess.denied
        ..afterRequest = LocationAccess.ready;
      final location = tracker();
      await location.checkAccess();
      location.track(true);
      expect(location.isTracking, isFalse);
      expect(location.needsPermission, isTrue);

      await location.requestAccess();

      expect(location.isTracking, isTrue);
      expect(location.needsPermission, isFalse);
    });

    test('not without a signed-in collector', () async {
      staffId = null;
      final location = tracker();
      await location.checkAccess();

      location.track(true);

      expect(location.isTracking, isFalse);
    });

    test('location switched off mid-tracking: stops, then resumes', () async {
      final location = tracker();
      await location.checkAccess();
      location.track(true);

      platform.accessNow = LocationAccess.serviceOff;
      platform.activeTracking!.addError(Exception('location off'));
      await pumpEventQueue();
      expect(location.isTracking, isFalse);
      expect(location.isOff, isTrue);

      platform.accessNow = LocationAccess.ready;
      await location.checkAccess();
      expect(location.isTracking, isTrue);
    });

    test('a passing error with location still on keeps tracking', () async {
      final location = tracker();
      await location.checkAccess();
      location.track(true);
      final stream = platform.activeTracking!;

      stream.addError(Exception('no fix this time'));
      await pumpEventQueue();

      expect(location.isTracking, isTrue);
      expect(platform.activeTracking, same(stream));
      stream.add(FakeLocationPlatform.accraFix);
      await pumpEventQueue();
      expect(store.points, hasLength(1));
    });

    test('ended by the phone: starts again when the app comes back',
        () async {
      final location = tracker();
      await location.checkAccess();
      location.track(true);

      await platform.activeTracking!.close();
      await pumpEventQueue();
      expect(location.isTracking, isFalse);

      location.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(location.isTracking, isTrue);
      expect(platform.tracking, hasLength(2));
    });

    test('no point for 15 minutes: started again when the app comes back',
        () async {
      final location = tracker();
      await location.checkAccess();
      location.track(true);
      final first = platform.activeTracking!;
      first.add(FakeLocationPlatform.accraFix);
      await pumpEventQueue();

      now = now.add(const Duration(minutes: 16));
      location.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();

      expect(platform.tracking, hasLength(2));
      expect(first.hasListener, isFalse);
      expect(location.isTracking, isTrue);
    });

    test('points coming in: nothing restarted on coming back', () async {
      final location = tracker();
      await location.checkAccess();
      location.track(true);
      now = now.add(const Duration(minutes: 16));
      platform.activeTracking!.add(FakeLocationPlatform.accraFix);
      await pumpEventQueue();

      location.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await pumpEventQueue();

      expect(platform.tracking, hasLength(1));
    });
  });

  group('getting location working', () {
    test('nothing is off before the first check', () {
      final location = tracker();
      expect(location.isOff, isFalse);
      expect(location.needsPermission, isFalse);
    });

    test('asks Android while it still can', () async {
      platform.accessNow = LocationAccess.denied;
      final location = tracker();

      await location.fixAccess();

      expect(platform.requests, 1);
    });

    test('said no for good: opens the app settings', () async {
      platform.accessNow = LocationAccess.deniedForever;
      final location = tracker();

      await location.fixAccess();

      expect(platform.requests, 0);
      expect(platform.appSettingsOpened, 1);
    });

    test("allowed but switched off: opens the phone's location settings",
        () async {
      platform.accessNow = LocationAccess.serviceOff;
      final location = tracker();

      await location.fixAccess();

      expect(platform.locationSettingsOpened, 1);
    });
  });
}
