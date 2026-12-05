import 'dart:convert';

import 'package:cash_client/provisioning/device_status.dart';
import 'package:cash_client/provisioning/provisioning_api.dart';
import 'package:cash_client/provisioning/provisioning_failure.dart';
import 'package:cash_client/provisioning/provisioning_problem.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const companyUrl = 'https://company.example.test';
  final now = DateTime.utc(2026, 12, 4, 9);
  late List<http.Request> requests;

  ProvisioningApi api(http.Response Function(http.Request) answer) {
    requests = [];
    return ProvisioningApi(
      baseUrl: companyUrl,
      now: () => now,
      client: MockClient((request) async {
        requests.add(request);
        return answer(request);
      }),
    );
  }

  http.Response error(int status, {String? code, Object? message}) =>
      http.Response(
        jsonEncode({
          'status': status,
          'message': message ?? 'Something',
          if (code != null) 'code': code,
        }),
        status,
      );

  Matcher failsWith(ProvisioningProblem problem) => throwsA(
        isA<ProvisioningFailure>().having((f) => f.problem, 'problem', problem),
      );

  test('register sends the app ID, phone ID and platform, no sign-in',
      () async {
    final provisioning = api((_) => http.Response(
          '{"registrationToken":"reg.token","expiresInSeconds":600}',
          200,
        ));

    final registration =
        await provisioning.register(appId: 'app-1', deviceId: 'phone-1');

    final request = requests.single;
    expect(request.url.toString(),
        '$companyUrl/api/v1/provisioning/devices/register');
    expect(jsonDecode(request.body),
        {'appId': 'app-1', 'deviceId': 'phone-1', 'platform': 'ANDROID'});
    expect(request.headers.containsKey('Authorization'), isFalse);
    expect(registration.token, 'reg.token');
    expect(registration.expiresAt, now.add(const Duration(minutes: 10)));
  });

  test('activate sends the token and code and returns the config', () async {
    final provisioning =
        api((_) => http.Response('{"config":"a.b.c"}', 200));

    final config = await provisioning.activate(
      registrationToken: 'reg.token',
      setupCode: 'K7MQ3XWP9HDA',
    );

    expect(requests.single.url.path, '/api/v1/provisioning/devices/activate');
    expect(jsonDecode(requests.single.body),
        {'registrationToken': 'reg.token', 'setupCode': 'K7MQ3XWP9HDA'});
    expect(config, 'a.b.c');
  });

  test('status reads ACTIVE, RELEASED and an updated config', () async {
    final active = api((_) => http.Response(
          '{"status":"ACTIVE","updatedConfig":null}',
          200,
        ));
    final result = await active.status('a.b.c');
    expect(jsonDecode(requests.single.body), {'config': 'a.b.c'});
    expect(result.status, DeviceStatus.active);
    expect(result.updatedConfig, isNull);

    final released = api((_) => http.Response(
          '{"status":"RELEASED","updatedConfig":"x.y.z"}',
          200,
        ));
    final second = await released.status('a.b.c');
    expect(second.status, DeviceStatus.released);
    expect(second.updatedConfig, 'x.y.z');

    final suspended = api((_) => http.Response('{"status":"SUSPENDED"}', 200));
    expect((await suspended.status('a.b.c')).status, DeviceStatus.suspended);
  });

  group('errors by code', () {
    final cases = {
      'INVALID_SETUP_CODE': (400, ProvisioningProblem.invalidSetupCode),
      'INVALID_TOKEN': (401, ProvisioningProblem.invalidToken),
      'CREDIT_UNION_INACTIVE': (403, ProvisioningProblem.creditUnionInactive),
      'DEVICE_ALREADY_TIED': (409, ProvisioningProblem.deviceAlreadyTied),
      'INVALID_CONFIG': (401, ProvisioningProblem.invalidConfig),
    };
    for (final entry in cases.entries) {
      test(entry.key, () {
        final (status, problem) = entry.value;
        final provisioning = api((_) => error(status, code: entry.key));
        expect(
          provisioning.activate(registrationToken: 't', setupCode: 'c'),
          failsWith(problem),
        );
      });
    }

    test('a validation error carries the field message', () async {
      final provisioning = api((_) => error(
            400,
            message: {'setupCode': 'Setup code is required'},
          ));
      await expectLater(
        provisioning.activate(registrationToken: 't', setupCode: ''),
        throwsA(isA<ProvisioningFailure>()
            .having((f) => f.problem, 'problem', ProvisioningProblem.validation)
            .having((f) => f.userMessage, 'message', 'Setup code is required')),
      );
    });

    test('409 without a code is a clash to retry', () {
      final provisioning = api((_) => error(409));
      expect(
        provisioning.activate(registrationToken: 't', setupCode: 'c'),
        failsWith(ProvisioningProblem.conflict),
      );
    });

    test('a server fault or no connection is unreachable', () {
      expect(api((_) => error(503)).status('a.b.c'),
          failsWith(ProvisioningProblem.unreachable));
      expect(api((_) => throw http.ClientException('offline')).status('a.b.c'),
          failsWith(ProvisioningProblem.unreachable));
    });

    test('an answer it cannot read is unexpected', () {
      expect(api((_) => http.Response('{"status":"MAYBE"}', 200)).status('x'),
          failsWith(ProvisioningProblem.unexpected));
      expect(
        api((_) => http.Response('not json', 200))
            .register(appId: 'a', deviceId: 'd'),
        failsWith(ProvisioningProblem.unexpected),
      );
    });
  });

  test('messages for the setup screen follow the spec', () {
    expect(
      const ProvisioningFailure(ProvisioningProblem.invalidSetupCode)
          .userMessage,
      "That setup code isn't valid. Check it with your credit union.",
    );
    expect(
      const ProvisioningFailure(ProvisioningProblem.creditUnionInactive)
          .userMessage,
      "This credit union's access is suspended. Contact Bynex Labs.",
    );
    expect(
      const ProvisioningFailure(ProvisioningProblem.unreachable).userMessage,
      "Can't reach the setup server. Check your connection and try again.",
    );
  });
}
