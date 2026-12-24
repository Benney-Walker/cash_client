import 'dart:convert';

import 'package:cash_client/provisioning/config_verifier.dart';
import 'package:cash_client/provisioning/kept_payments_note.dart';
import 'package:cash_client/provisioning/provisioning_api.dart';
import 'package:cash_client/provisioning/provisioning_controller.dart';
import 'package:cash_client/provisioning/provisioning_failure.dart';
import 'package:cash_client/provisioning/provisioning_problem.dart';
import 'package:cash_client/provisioning/provisioning_stage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/config_signer.dart';
import '../support/fakes.dart';
import '../support/memory_identity_store.dart';

void main() {
  final now = DateTime.utc(2026, 12, 4, 9);
  late ConfigSigner signer;
  late MemoryIdentityStore store;
  late List<http.Request> requests;
  late http.Response Function(http.Request) answer;

  setUp(() async {
    signer = await ConfigSigner.create();
    store = MemoryIdentityStore();
    requests = [];
    answer = (_) => http.Response('{}', 500);
  });

  ProvisioningController controller({
    String? deviceId = ConfigSigner.deviceId,
    String developmentBackendUrl = '',
    bool isBuildConfigured = true,
  }) =>
      ProvisioningController(
        store: store,
        deviceIds: FakeDeviceId(deviceId),
        api: ProvisioningApi(
          baseUrl: 'https://company.example.test',
          client: MockClient((request) async {
            requests.add(request);
            return answer(request);
          }),
        ),
        verifier: ConfigVerifier(
          keyId: ConfigSigner.keyId,
          publicKey: signer.publicKey,
        ),
        developmentBackendUrl: developmentBackendUrl,
        isBuildConfigured: isBuildConfigured,
        now: () => now,
        newAppId: () => ConfigSigner.appId,
      );

  /// Which device endpoint a request went to.
  String path(http.Request request) =>
      switch (request.url.path.split('/').last) {
        'device-registrations' => 'register',
        'device-activations' => 'activate',
        'device-status-checks' => 'status',
        final other => other,
      };

  http.Response registered() =>
      http.Response('{"registrationToken":"reg.token"}', 200);

  /// An error answer as the company backend sends it today: `code` is only
  /// the HTTP status name, so the app goes by the status.
  http.Response error(int status, String code) =>
      http.Response(jsonEncode({'status': status, 'code': code}), status);

  group('at start', () {
    test('a first launch makes and keeps an app ID and shows setup',
        () async {
      final provisioning = controller();

      await provisioning.start();

      expect(provisioning.stage, ProvisioningStage.setup);
      expect(store.appId, ConfigSigner.appId);
      expect(store.deviceId, ConfigSigner.deviceId);
      expect(requests, isEmpty);
    });

    test('a stored valid config opens the credit union, then checks status',
        () async {
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign(ConfigSigner.payload());
      answer = (_) => http.Response('{"status":"ACTIVE"}', 200);
      final provisioning = controller();

      await provisioning.start();
      await pumpEventQueue();

      expect(provisioning.stage, ProvisioningStage.ready);
      expect(provisioning.config!.creditUnionName, 'Tarkwa Credit Union');
      expect(requests.map(path), ['status']);
    });

    test('a changed or foreign config is deleted and setup shown', () async {
      final stranger = await ConfigSigner.create();
      store
        ..appId = ConfigSigner.appId
        ..config = await stranger.sign(ConfigSigner.payload());
      final provisioning = controller();

      await provisioning.start();

      expect(provisioning.stage, ProvisioningStage.setup);
      expect(store.config, isNull);
    });

    test("without the phone's ID, setup says why", () async {
      final provisioning = controller(deviceId: null);

      await provisioning.start();

      expect(provisioning.stage, ProvisioningStage.setup);
      expect(provisioning.startError, contains("phone's ID"));
    });

    test('a build without the company key or address keeps the config and '
        'says so', () async {
      store.config = 'stored.config.value';
      final provisioning = controller(isBuildConfigured: false);

      await provisioning.start();

      expect(provisioning.stage, ProvisioningStage.setup);
      expect(provisioning.startError, contains('Contact Bynex Labs'));
      expect(store.config, 'stored.config.value');
    });

    test('a developer build with API_BASE_URL skips setup', () async {
      final provisioning =
          controller(developmentBackendUrl: 'http://10.0.2.2:8080');

      await provisioning.start();

      expect(provisioning.stage, ProvisioningStage.ready);
      expect(provisioning.config!.isDevelopment, isTrue);
      expect(provisioning.config!.databaseFileName, 'cash_client.db');
      expect(requests, isEmpty);
    });
  });

  group('setting up', () {
    late String config;

    setUp(() async {
      config = await signer.sign(ConfigSigner.payload());
    });

    test('registers, activates with the code, keeps the config', () async {
      answer = (request) => path(request) == 'register'
          ? registered()
          : http.Response(jsonEncode({'config': config}), 200);
      final provisioning = controller();
      await provisioning.start();

      await provisioning.activate('k7mq 3xwp-9hda');

      expect(requests.map(path), ['register', 'activate']);
      expect(jsonDecode(requests.first.body)['deviceName'], FakeDeviceId.name);
      expect(jsonDecode(requests.last.body)['setupCode'], 'K7MQ3XWP9HDA');
      expect(store.config, config);
      expect(provisioning.stage, ProvisioningStage.ready);
      expect(provisioning.config!.backendBaseUrl, ConfigSigner.backendBaseUrl);
    });

    test('a wrong code keeps the token for the next try', () async {
      var tries = 0;
      answer = (request) {
        if (path(request) == 'register') {
          return registered();
        }
        tries++;
        return tries == 1
            ? error(400, 'BAD_REQUEST')
            : http.Response(jsonEncode({'config': config}), 200);
      };
      final provisioning = controller();
      await provisioning.start();

      await expectLater(
        provisioning.activate('K7MQ-3XWP-0000'),
        throwsA(isA<ProvisioningFailure>().having((f) => f.problem,
            'problem', ProvisioningProblem.invalidSetupCode)),
      );
      await provisioning.activate('K7MQ-3XWP-9HDA');

      expect(requests.map(path), ['register', 'activate', 'activate']);
    });

    test('an expired token: registers again silently and retries once',
        () async {
      var activations = 0;
      answer = (request) {
        if (path(request) == 'register') {
          return registered();
        }
        activations++;
        return activations == 1
            ? error(401, 'UNAUTHORIZED')
            : http.Response(jsonEncode({'config': config}), 200);
      };
      final provisioning = controller();
      await provisioning.start();

      await provisioning.activate('K7MQ-3XWP-9HDA');

      expect(requests.map(path),
          ['register', 'activate', 'register', 'activate']);
      expect(provisioning.stage, ProvisioningStage.ready);
    });

    test('a phone tied to another credit union is refused with the message',
        () async {
      answer = (request) => path(request) == 'register'
          ? registered()
          : error(409, 'CONFLICT');
      final provisioning = controller();
      await provisioning.start();

      await expectLater(
        provisioning.activate('K7MQ-3XWP-9HDA'),
        throwsA(isA<ProvisioningFailure>().having(
          (f) => f.userMessage,
          'message',
          contains('already set up for another credit union'),
        )),
      );
      expect(provisioning.stage, ProvisioningStage.setup);
    });

    test('a short code never reaches the server', () async {
      final provisioning = controller();
      await provisioning.start();

      await expectLater(
        provisioning.activate('K7MQ'),
        throwsA(isA<ProvisioningFailure>().having((f) => f.userMessage,
            'message', 'Enter the 12-character setup code.')),
      );
      expect(requests, isEmpty);
    });

    test('a config for another phone is refused, not stored', () async {
      final foreign = await signer.sign(
        ConfigSigner.payload({'deviceId': 'another-phone'}),
      );
      answer = (request) => path(request) == 'register'
          ? registered()
          : http.Response(jsonEncode({'config': foreign}), 200);
      final provisioning = controller();
      await provisioning.start();

      await expectLater(
        provisioning.activate('K7MQ-3XWP-9HDA'),
        throwsA(isA<ProvisioningFailure>()),
      );
      expect(store.config, isNull);
    });
  });

  group('the status check', () {
    Future<ProvisioningController> ready(
      http.Response Function(http.Request) status,
    ) async {
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign(ConfigSigner.payload());
      answer = status;
      final provisioning = controller();
      await provisioning.start();
      await pumpEventQueue();
      return provisioning;
    }

    test('released: signs out, keeps a note of payments, shows setup',
        () async {
      store.kept = const [];
      answer = (_) => http.Response('{"status":"RELEASED"}', 200);
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign(ConfigSigner.payload());
      final provisioning = controller();
      var signedOut = false;
      provisioning.onReleased = (config) async {
        signedOut = true;
        return 3;
      };

      await provisioning.start();
      await pumpEventQueue();

      expect(signedOut, isTrue);
      expect(provisioning.stage, ProvisioningStage.setup);
      expect(store.config, isNull);
      expect(store.appId, ConfigSigner.appId);
      final note = provisioning.keptPayments.single;
      expect(note.count, 3);
      expect(note.message,
          startsWith('3 payments from Tarkwa Credit Union are still'));
    });

    test('a config the company backend refuses (401) is treated as released',
        () async {
      final provisioning = await ready((_) => error(401, 'UNAUTHORIZED'));

      expect(provisioning.stage, ProvisioningStage.setup);
      expect(store.config, isNull);
    });

    test('unreachable: carries on with the stored config', () async {
      final provisioning =
          await ready((_) => throw http.ClientException('offline'));

      expect(provisioning.stage, ProvisioningStage.ready);
      expect(store.config, isNotNull);
    });

    test('an updated config replaces the stored one', () async {
      final updated = await signer.sign(ConfigSigner.payload({
        'backendBaseUrl': 'https://new.tarkwacu.com',
        'iat': 1764900000,
      }));
      final provisioning = await ready((_) => http.Response(
            jsonEncode({'status': 'ACTIVE', 'updatedConfig': updated}),
            200,
          ));

      expect(store.config, updated);
      expect(provisioning.config!.backendBaseUrl, 'https://new.tarkwacu.com');
    });

    test('an updated config that fails the checks is ignored', () async {
      final stranger = await ConfigSigner.create();
      final forged = await stranger.sign(ConfigSigner.payload({
        'backendBaseUrl': 'https://evil.example',
      }));
      final provisioning = await ready((_) => http.Response(
            jsonEncode({'status': 'ACTIVE', 'updatedConfig': forged}),
            200,
          ));

      expect(provisioning.config!.backendBaseUrl, ConfigSigner.backendBaseUrl);
      expect(store.config, isNot(forged));
    });

    test('setting up for the same credit union again clears its note',
        () async {
      store.kept = const [
        KeptPaymentsNote(
          creditUnionId: ConfigSigner.creditUnionId,
          creditUnionName: 'Tarkwa Credit Union',
          count: 2,
        ),
      ];
      final config = await signer.sign(ConfigSigner.payload());
      answer = (request) => path(request) == 'register'
          ? registered()
          : http.Response(jsonEncode({'config': config}), 200);
      final provisioning = controller();
      await provisioning.start();
      expect(provisioning.keptPayments, hasLength(1));

      await provisioning.activate('K7MQ-3XWP-9HDA');

      expect(provisioning.keptPayments, isEmpty);
      expect(store.kept, isEmpty);
    });
  });

  group('suspension (company backend doc, Part 3.4 and 3.7)', () {
    Future<ProvisioningController> setUpPhone({
      int? suspendedWaiting,
      required http.Response Function(http.Request) status,
    }) async {
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign(ConfigSigner.payload())
        ..suspendedWaiting = suspendedWaiting;
      answer = status;
      return controller();
    }

    http.Response statusOf(String value) =>
        http.Response(jsonEncode({'status': value}), 200);

    test('SUSPENDED: signs out, keeps the config, shows the suspended screen',
        () async {
      final provisioning =
          await setUpPhone(status: (_) => statusOf('SUSPENDED'));
      var signedOut = false;
      provisioning.onSuspended = (config) async {
        signedOut = true;
        return 3;
      };

      await provisioning.start();
      await pumpEventQueue();

      expect(signedOut, isTrue);
      expect(provisioning.stage, ProvisioningStage.suspended);
      expect(provisioning.config!.creditUnionName, 'Tarkwa Credit Union');
      expect(provisioning.waitingPayments, 3);
      expect(store.config, isNotNull);
      expect(store.appId, ConfigSigner.appId);
      expect(store.suspendedWaiting, 3);
    });

    test('reopens on the suspended screen, and returns to sign-in once '
        'ACTIVE', () async {
      final provisioning = await setUpPhone(
        suspendedWaiting: 2,
        status: (_) => statusOf('ACTIVE'),
      );

      await provisioning.start();
      expect(provisioning.stage, ProvisioningStage.suspended);
      expect(provisioning.waitingPayments, 2);
      await pumpEventQueue();

      expect(provisioning.stage, ProvisioningStage.ready);
      expect(store.suspendedWaiting, isNull);
    });

    test('Try again: unreachable stays suspended and says so', () async {
      final provisioning = await setUpPhone(
        suspendedWaiting: 0,
        status: (_) => throw http.ClientException('offline'),
      );
      await provisioning.start();
      await pumpEventQueue();

      final reached = await provisioning.tryAgain();

      expect(reached, isFalse);
      expect(provisioning.stage, ProvisioningStage.suspended);
    });

    test("the credit union's backend saying SERVICE_SUSPENDED suspends at once",
        () async {
      final provisioning = await setUpPhone(status: (_) => statusOf('ACTIVE'));
      await provisioning.start();
      await pumpEventQueue();
      provisioning.onSuspended = (config) async => 1;

      await provisioning.reportServiceSuspended();

      expect(provisioning.stage, ProvisioningStage.suspended);
      expect(store.suspendedWaiting, 1);
    });

    test('released while suspended: setup, with the waiting payments kept',
        () async {
      final provisioning = await setUpPhone(
        suspendedWaiting: 4,
        status: (_) => statusOf('RELEASED'),
      );
      provisioning.onReleased = (config) async => 0;

      await provisioning.start();
      await pumpEventQueue();

      expect(provisioning.stage, ProvisioningStage.setup);
      expect(store.config, isNull);
      expect(store.suspendedWaiting, isNull);
      expect(provisioning.keptPayments.single.count, 4);
    });

    test('one status check at a time', () async {
      final provisioning = await setUpPhone(status: (_) => statusOf('ACTIVE'));
      await provisioning.start();
      await pumpEventQueue();
      requests.clear();

      await Future.wait([
        provisioning.checkStatus(),
        provisioning.checkStatus(),
      ]);

      expect(requests, hasLength(1));
      expect(provisioning.lastSuccessfulCheck, now);
    });

    test('a developer build: Try again goes back to sign-in', () async {
      final provisioning =
          controller(developmentBackendUrl: 'http://10.0.2.2:8080');
      await provisioning.start();
      await provisioning.reportServiceSuspended();
      expect(provisioning.stage, ProvisioningStage.suspended);

      await provisioning.tryAgain();

      expect(provisioning.stage, ProvisioningStage.ready);
    });
  });
}
