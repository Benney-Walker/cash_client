import 'dart:convert';

import 'package:cash_client/api/api_exception.dart';
import 'package:cash_client/api/suspension_aware_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final suspendedBody = jsonEncode({
    'status': 403,
    'error': 'Forbidden',
    'message': "This credit union's service is suspended. Contact Bynex Labs.",
    'code': 'SERVICE_SUSPENDED',
  });

  SuspensionAwareClient client(http.Response answer, void Function() onSuspended) =>
      SuspensionAwareClient(
        MockClient((_) async => answer),
        onSuspended: onSuspended,
      );

  test('a 403 SERVICE_SUSPENDED is reported and passed on unchanged',
      () async {
    var reported = 0;
    final watched = client(http.Response(suspendedBody, 403), () => reported++);

    final response = await watched.get(Uri.parse('https://cu.example/api/x'));

    expect(reported, 1);
    expect(response.statusCode, 403);
    expect(response.body, suspendedBody);
  });

  test('any other answer is not', () async {
    var reported = 0;
    final forbidden = client(
      http.Response('{"status":403,"message":"Collectors only"}', 403),
      () => reported++,
    );
    final ok = client(http.Response('{}', 200), () => reported++);

    await forbidden.get(Uri.parse('https://cu.example/api/x'));
    await ok.get(Uri.parse('https://cu.example/api/x'));

    expect(reported, 0);
  });

  test('ApiException tells suspension apart from an ordinary 403', () {
    expect(ApiException.fromResponse(403, suspendedBody).failure,
        ApiFailure.serviceSuspended);
    expect(ApiException.fromResponse(403, '{"message":"No"}').failure,
        ApiFailure.forbidden);
    expect(ApiException.isServiceSuspended('not json'), isFalse);
  });
}
