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
  late List<http.Request> requests;

  ProvisioningApi api(http.Response Function(http.Request) answer) {
    requests = [];
    return ProvisioningApi(
      baseUrl: companyUrl,
      client: MockClient((request) async {
        requests.add(request);
        return answer(request);
      }),
    );
  }

  /// An error answer; without [code] the app goes by the status.
  http.Response error(int status, {String? code, Object? message}) =>
      http.Response(
        jsonEncode({
          'status': status,
          'message': message ?? 'Something',
          'code': ?code,
        }),
        status,
      );

  Matcher failsWith(ProvisioningProblem problem) => throwsA(
        isA<ProvisioningFailure>().having((f) => f.problem, 'problem', problem),
      );

  Future<String> activate(ProvisioningApi provisioning) =>
      provisioning.activate(registrationToken: 't', setupCode: 'c');

  test('register sends the app ID, phone ID, name and platform, no sign-in',
      () async {
    final provisioning =
        api((_) => http.Response('{"registrationToken":"reg.token"}', 200));

    final registration = await provisioning.register(
      appId: 'app-1',
      deviceId: 'phone-1',
      deviceName: 'samsung SM-A155F',
    );

    final request = requests.single;
    expect(request.url.toString(), '$companyUrl/api/v1/device-registrations');
    expect(jsonDecode(request.body), {
      'appId': 'app-1',
      'deviceId': 'phone-1',
      'deviceName': 'samsung SM-A155F',
      'platform': 'ANDROID',
    });
    expect(request.headers.containsKey('Authorization'), isFalse);
    expect(registration.token, 'reg.token');
  });

  test('activate sends the token and code and returns the config', () async {
    final provisioning =
        api((_) => http.Response('{"config":"a.b.c"}', 200));

    final config = await provisioning.activate(
      registrationToken: 'reg.token',
      setupCode: 'K7MQ3XWP9HDA',
    );

    expect(requests.single.url.path, '/api/v1/device-activations');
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
    expect(requests.single.url.path, '/api/v1/device-status-checks');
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
    final codes = {
      'INVALID_SETUP_CODE': (400, ProvisioningProblem.invalidSetupCode),
      'INVALID_REGISTRATION_TOKEN': (401, ProvisioningProblem.invalidToken),
      'CREDIT_UNION_INACTIVE': (403, ProvisioningProblem.creditUnionInactive),
      'DEVICE_ALREADY_TIED': (409, ProvisioningProblem.deviceAlreadyTied),
    };
    for (final MapEntry(key: code, value: (status, problem))
        in codes.entries) {
      test('activation $code is $problem', () {
        expect(activate(api((_) => error(status, code: code))),
            failsWith(problem));
      });
    }

    test('a status check INVALID_CONFIG means the config is invalid', () {
      expect(api((_) => error(401, code: 'INVALID_CONFIG')).status('a.b.c'),
          failsWith(ProvisioningProblem.invalidConfig));
    });

    test('a code the app does not know is unexpected, whatever the status',
        () {
      expect(activate(api((_) => error(400, code: 'MALFORMED_BODY'))),
          failsWith(ProvisioningProblem.unexpected));
    });
  });

  group('errors without a code, by status', () {
    final activation = {
      400: ProvisioningProblem.invalidSetupCode,
      401: ProvisioningProblem.invalidToken,
      403: ProvisioningProblem.creditUnionInactive,
      409: ProvisioningProblem.deviceAlreadyTied,
    };
    for (final MapEntry(key: status, value: problem) in activation.entries) {
      test('activation $status is $problem', () {
        expect(activate(api((_) => error(status))), failsWith(problem));
      });
    }

    test('a status check 401 means the config is invalid', () {
      expect(api((_) => error(401)).status('a.b.c'),
          failsWith(ProvisioningProblem.invalidConfig));
    });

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

    test('any other status is unexpected', () {
      expect(activate(api((_) => error(404))),
          failsWith(ProvisioningProblem.unexpected));
      expect(api((_) => error(409)).status('a.b.c'),
          failsWith(ProvisioningProblem.unexpected));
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
        api((_) => http.Response('not json', 200)).register(
          appId: 'a',
          deviceId: 'd',
          deviceName: 'n',
        ),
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
