import 'package:cash_client/sync/server_keep_alive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/fakes.dart';

void main() {
  late List<Uri> calls;

  ServerKeepAlive keepAliveAnswering(Future<http.Response> Function() answer) {
    calls = [];
    return ServerKeepAlive(
      baseUrl: testBaseUrl,
      client: MockClient((request) {
        calls.add(request.url);
        return answer();
      }),
    );
  }

  ServerKeepAlive workingKeepAlive() =>
      keepAliveAnswering(() async => http.Response('{"status":"UP"}', 200));

  testWidgets('calls the health check every 8 minutes, the first after 8',
      (tester) async {
    final alive = workingKeepAlive()..start();

    await tester.pump(const Duration(minutes: 7, seconds: 59));
    expect(calls, isEmpty);

    await tester.pump(const Duration(seconds: 1));
    expect(calls.single, Uri.parse('$testBaseUrl/actuator/health'));

    await tester.pump(ServerKeepAlive.every);
    expect(calls, hasLength(2));
    // In the test body: pending timers are checked before tear-downs run.
    alive.stop();
  });

  testWidgets('stops calling once stopped', (tester) async {
    final alive = workingKeepAlive()..start();
    await tester.pump(ServerKeepAlive.every);
    alive.stop();

    await tester.pump(ServerKeepAlive.every * 3);

    expect(calls, hasLength(1));
    expect(alive.isRunning, isFalse);
  });

  testWidgets('starting twice keeps one timer', (tester) async {
    final alive = workingKeepAlive()
      ..start()
      ..start();

    await tester.pump(ServerKeepAlive.every);
    alive.stop();

    expect(calls, hasLength(1));
  });

  testWidgets('a failed call is skipped and the next still comes',
      (tester) async {
    final alive = keepAliveAnswering(
      () async => throw http.ClientException('No connection'),
    )..start();

    await tester.pump(ServerKeepAlive.every);
    await tester.pump(ServerKeepAlive.every);

    expect(calls, hasLength(2));
    expect(alive.isRunning, isTrue);
    alive.stop();
  });
}
