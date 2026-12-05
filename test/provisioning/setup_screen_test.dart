import 'dart:async';
import 'dart:convert';

import 'package:cash_client/app/credit_union_runtime.dart';
import 'package:cash_client/app/provisioning_gate.dart';
import 'package:cash_client/provisioning/config_verifier.dart';
import 'package:cash_client/provisioning/credit_union_config.dart';
import 'package:cash_client/provisioning/kept_payments_note.dart';
import 'package:cash_client/provisioning/provisioning_api.dart';
import 'package:cash_client/provisioning/provisioning_controller.dart';
import 'package:cash_client/provisioning/setup_screen.dart';
import 'package:cash_client/provisioning/suspended_screen.dart';
import 'package:cash_client/settings/theme_controller.dart';
import 'package:cash_client/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/config_signer.dart';
import '../support/fakes.dart';
import '../support/memory_identity_store.dart';

void main() {
  late ConfigSigner signer;
  late MemoryIdentityStore store;
  late http.Response Function(http.Request) answer;
  late List<CreditUnionConfig> started;
  late int sessionsCleared;

  setUp(() async {
    signer = await ConfigSigner.create();
    store = MemoryIdentityStore();
    answer = (_) => http.Response('{}', 500);
    started = [];
    sessionsCleared = 0;
  });

  ProvisioningController controller({bool isBuildConfigured = true}) =>
      ProvisioningController(
        store: store,
        deviceIds: const FakeDeviceId(ConfigSigner.deviceId),
        api: ProvisioningApi(
          baseUrl: 'https://company.example.test',
          client: MockClient((request) async => answer(request)),
        ),
        verifier: ConfigVerifier(
          keyId: ConfigSigner.keyId,
          publicKey: signer.publicKey,
        ),
        isBuildConfigured: isBuildConfigured,
        newAppId: () => ConfigSigner.appId,
      );

  /// The gate, with the credit union's app replaced by a marker, since the
  /// runtime needs the phone's plugins.
  Future<ProvisioningController> pumpGate(
    WidgetTester tester, {
    ThemeData? theme,
    bool isBuildConfigured = true,
  }) async {
    final provisioning = controller(isBuildConfigured: isBuildConfigured);
    await provisioning.start();
    final themeController = ThemeController(MemoryThemeModeStore());
    await tester.pumpWidget(MaterialApp(
      theme: theme ?? AppTheme.light,
      home: ProvisioningGate(
        controller: provisioning,
        theme: themeController,
        appInfo: testAppInfo,
        startRuntime: (config) async {
          started.add(config);
          // Never completes: the host keeps its spinner.
          return Completer<CreditUnionRuntime>().future;
        },
        clearStoredSession: () async => sessionsCleared++,
      ),
    ));
    await tester.pump();
    return provisioning;
  }

  testWidgets('a phone that is not set up shows setup (M1)', (tester) async {
    await pumpGate(tester);

    expect(find.byType(SetupScreen), findsOneWidget);
    expect(find.text('Set up this phone'), findsOneWidget);
    expect(find.text('Setup code from your credit union'), findsOneWidget);
    expect(
      find.text('This phone will only work with that credit union. Only '
          'Bynex Labs can change it.'),
      findsOneWidget,
    );
  });

  testWidgets('the code is formatted as it is typed', (tester) async {
    await pumpGate(tester);

    await tester.enterText(find.byKey(const Key('setup.code')), 'k7mq3xwp9hda');

    expect(find.text('K7MQ-3XWP-9HDA'), findsOneWidget);
  });

  testWidgets('an accepted code opens the credit union', (tester) async {
    final config = await signer.sign(ConfigSigner.payload());
    answer = (request) => request.url.path.endsWith('register')
        ? http.Response(
            '{"registrationToken":"t","expiresInSeconds":600}', 200)
        : http.Response(jsonEncode({'config': config}), 200);
    await pumpGate(tester);

    await tester.enterText(find.byKey(const Key('setup.code')), 'K7MQ3XWP9HDA');
    await tester.tap(find.byKey(const Key('setup.submit')));
    await tester.pump();
    await tester.pump();

    expect(find.byType(SetupScreen), findsNothing);
    expect(started.single.creditUnionName, 'Tarkwa Credit Union');
  });

  testWidgets('a refused code shows the message and stays', (tester) async {
    answer = (request) => request.url.path.endsWith('register')
        ? http.Response(
            '{"registrationToken":"t","expiresInSeconds":600}', 200)
        : http.Response('{"status":400,"code":"INVALID_SETUP_CODE"}', 400);
    await pumpGate(tester);

    await tester.enterText(find.byKey(const Key('setup.code')), 'K7MQ3XWP9HDA');
    await tester.tap(find.byKey(const Key('setup.submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('setup.error')), findsOneWidget);
    expect(
      find.text("That setup code isn't valid. Check it with your credit "
          'union.'),
      findsOneWidget,
    );
    expect(find.byType(SetupScreen), findsOneWidget);
  });

  testWidgets('payments kept after a release are mentioned', (tester) async {
    store.kept = const [
      KeptPaymentsNote(
        creditUnionId: 'cu-1',
        creditUnionName: 'Tarkwa Credit Union',
        count: 1,
      ),
    ];
    await pumpGate(tester);

    expect(
      find.text('1 payment from Tarkwa Credit Union is still on this phone. '
          "They're sent only if this phone is set up for Tarkwa Credit Union "
          'again.'),
      findsOneWidget,
    );
  });

  testWidgets('a build without the company key says so and cannot submit',
      (tester) async {
    await pumpGate(tester, isBuildConfigured: false);

    expect(find.byKey(const Key('setup.startError')), findsOneWidget);
    await tester.tap(find.byKey(const Key('setup.submit')));
    await tester.pump();
    expect(find.byType(SetupScreen), findsOneWidget);
  });

  testWidgets('a set-up phone opens its credit union straight away',
      (tester) async {
    store
      ..appId = ConfigSigner.appId
      ..config = await signer.sign(ConfigSigner.payload());
    answer = (_) => http.Response('{"status":"ACTIVE"}', 200);

    await pumpGate(tester);

    expect(find.byType(SetupScreen), findsNothing);
    expect(started.single.creditUnionId, ConfigSigner.creditUnionId);
  });

  testWidgets('fits a 360dp phone in both themes', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    store.kept = const [
      KeptPaymentsNote(
        creditUnionId: 'cu-1',
        creditUnionName: 'A Credit Union With A Rather Long Name',
        count: 12,
      ),
    ];

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await pumpGate(tester, theme: theme);
      expect(tester.takeException(), isNull);
    }
  });

  group('suspended screen (design X1)', () {
    testWidgets('a suspended credit union opens on it, with the count',
        (tester) async {
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign(ConfigSigner.payload())
        ..suspendedWaiting = 3;
      answer = (_) => http.Response('{"status":"SUSPENDED"}', 200);

      await pumpGate(tester);

      expect(find.byType(SuspendedScreen), findsOneWidget);
      expect(find.text('Tarkwa Credit Union'), findsOneWidget);
      expect(find.text("This credit union's access is suspended."),
          findsOneWidget);
      expect(
        find.text("3 payments are waiting on this phone. They're sent once "
            'access is back.'),
        findsOneWidget,
      );
      expect(started, isEmpty);
    });

    testWidgets('Try again while still suspended says so', (tester) async {
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign(ConfigSigner.payload())
        ..suspendedWaiting = 0;
      answer = (_) => http.Response('{"status":"SUSPENDED"}', 200);
      await pumpGate(tester);

      await tester.tap(find.byKey(const Key('suspended.tryAgain')));
      await tester.pump();
      await tester.pump();

      expect(find.text('Access is still suspended.'), findsOneWidget);
      expect(find.byKey(const Key('suspended.waiting')), findsNothing);
    });

    testWidgets('Try again once access is back opens sign-in',
        (tester) async {
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign(ConfigSigner.payload())
        ..suspendedWaiting = 0;
      answer = (_) => http.Response('{"status":"SUSPENDED"}', 200);
      await pumpGate(tester);
      answer = (_) => http.Response('{"status":"ACTIVE"}', 200);

      await tester.tap(find.byKey(const Key('suspended.tryAgain')));
      await tester.pump();
      await tester.pump();

      expect(find.byType(SuspendedScreen), findsNothing);
      expect(started.single.creditUnionId, ConfigSigner.creditUnionId);
    });

    testWidgets('suspension with no app open clears the stored sign-in',
        (tester) async {
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign(ConfigSigner.payload());
      answer = (_) => http.Response('{"status":"ACTIVE"}', 200);
      // The credit union's app never finishes opening here.
      final provisioning = await pumpGate(tester);
      answer = (_) => http.Response('{"status":"SUSPENDED"}', 200);

      await provisioning.checkStatus();
      await tester.pump();

      expect(find.byType(SuspendedScreen), findsOneWidget);
      expect(sessionsCleared, 1);
    });

    testWidgets('fits a 360dp phone in both themes', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign(ConfigSigner.payload(
          {'creditUnionName': 'A Credit Union With A Rather Long Name Indeed'},
        ))
        ..suspendedWaiting = 12;
      answer = (_) => http.Response('{"status":"SUSPENDED"}', 200);

      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await pumpGate(tester, theme: theme);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
