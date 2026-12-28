import 'dart:math';

import 'package:cash_client/provisioning/config_verifier.dart';
import 'package:cash_client/provisioning/provisioning_api.dart';
import 'package:cash_client/provisioning/provisioning_controller.dart';
import 'package:cash_client/provisioning/status_check_schedule.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/config_signer.dart';
import '../support/fakes.dart';
import '../support/memory_identity_store.dart';

/// A Random whose offset is always the largest, so the timing is known.
class _LargestOffset implements Random {
  @override
  int nextInt(int max) => max - 1;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

void main() {
  late ConfigSigner signer;
  late int checks;
  late DateTime now;

  setUp(() async {
    signer = await ConfigSigner.create();
    checks = 0;
    now = DateTime.utc(2026, 12, 5, 9);
  });

  Future<ProvisioningController> readyPhone() async {
    final store = MemoryIdentityStore(
      appId: ConfigSigner.appId,
      config: await signer.sign(ConfigSigner.payload()),
    );
    final provisioning = ProvisioningController(
      store: store,
      deviceIds: const FakeDeviceId(ConfigSigner.deviceId),
      api: ProvisioningApi(
        baseUrl: 'https://company.example.test',
        client: MockClient((_) async {
          checks++;
          return http.Response('{"status":"ACTIVE"}', 200);
        }),
      ),
      verifier: ConfigVerifier(
        keyId: ConfigSigner.keyId,
        publicKey: signer.publicKey,
      ),
      now: () => now,
      newAppId: () => ConfigSigner.appId,
    );
    await provisioning.start();
    return provisioning;
  }

  testWidgets('every 30 minutes plus the offset while in the foreground',
      (tester) async {
    final provisioning = await tester.runAsync(readyPhone);
    // Lets the check at start finish before counting.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    final startChecks = checks;
    final schedule = StatusCheckSchedule(
      provisioning!,
      now: () => now,
      random: _LargestOffset(),
    )..start();
    addTearDown(schedule.stop);

    await tester.pump(const Duration(minutes: 30));
    expect(checks, startChecks);
    await tester.pump(const Duration(minutes: 5));
    await tester.idle();
    expect(checks, startChecks + 1);
    schedule.stop();
  });

  testWidgets('back in the foreground: checks, unless one just succeeded',
      (tester) async {
    final provisioning = await tester.runAsync(readyPhone);
    // Lets the check at start finish before counting.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    final schedule = StatusCheckSchedule(
      provisioning!,
      now: () => now,
      random: _LargestOffset(),
    )..start();
    addTearDown(schedule.stop);
    final afterStart = checks;

    // The start check succeeded a moment ago.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.idle();
    expect(checks, afterStart);

    now = now.add(const Duration(minutes: 6));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.idle();
    expect(checks, afterStart + 1);
    schedule.stop();
  });
}
