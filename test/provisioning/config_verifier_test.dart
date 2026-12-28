import 'package:cash_client/provisioning/config_rejected.dart';
import 'package:cash_client/provisioning/config_verifier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/config_signer.dart';

void main() {
  late ConfigSigner signer;
  late ConfigVerifier verifier;

  setUp(() async {
    signer = await ConfigSigner.create();
    verifier = ConfigVerifier(
      keyId: ConfigSigner.keyId,
      publicKey: signer.publicKey,
    );
  });

  Future<Object> verify(
    String raw, {
    String appId = ConfigSigner.appId,
    String deviceId = ConfigSigner.deviceId,
  }) =>
      verifier.verify(raw, appId: appId, deviceId: deviceId);

  test('a config from the company backend gives the credit union', () async {
    final raw = await signer.sign(ConfigSigner.payload());

    final config = await verifier.verify(
      raw,
      appId: ConfigSigner.appId,
      deviceId: ConfigSigner.deviceId,
    );

    expect(config.creditUnionId, ConfigSigner.creditUnionId);
    expect(config.creditUnionName, 'Tarkwa Credit Union');
    expect(config.backendBaseUrl, 'https://api.tarkwacu.com');
    expect(config.raw, raw);
    expect(config.databaseFileName,
        'cash_client_${ConfigSigner.creditUnionId}.db');
  });

  test('a trailing slash on the backend address is dropped', () async {
    final raw = await signer.sign(
      ConfigSigner.payload({'backendBaseUrl': 'https://api.tarkwacu.com/'}),
    );

    final config = await verifier.verify(
      raw,
      appId: ConfigSigner.appId,
      deviceId: ConfigSigner.deviceId,
    );

    expect(config.backendBaseUrl, 'https://api.tarkwacu.com');
  });

  group('password reset website (optional passwordResetUrl)', () {
    Future<String?> resetUrlFrom(Object? claim) async {
      final raw = await signer.sign(
        ConfigSigner.payload({'passwordResetUrl': claim}),
      );
      final config = await verifier.verify(
        raw,
        appId: ConfigSigner.appId,
        deviceId: ConfigSigner.deviceId,
      );
      return config.passwordResetUrl;
    }

    test('is read when the config has one', () async {
      expect(await resetUrlFrom('https://reset.tarkwacu.com/password-reset'),
          'https://reset.tarkwacu.com/password-reset');
    });

    test('is null when the config has none', () async {
      expect(await resetUrlFrom(null), isNull);
    });

    test('an unusable address counts as none; the config still works',
        () async {
      expect(await resetUrlFrom('http://reset.tarkwacu.com'), isNull);
      expect(await resetUrlFrom('not an address'), isNull);
      expect(await resetUrlFrom(42), isNull);
    });
  });

  group('refused', () {
    Matcher refused() => throwsA(isA<ConfigRejected>());

    test('an edited payload', () async {
      final raw = await signer.sign(ConfigSigner.payload());
      final other = await signer.sign(
        ConfigSigner.payload({'backendBaseUrl': 'https://evil.example'}),
      );
      final parts = raw.split('.');
      final tampered = '${parts[0]}.${other.split('.')[1]}.${parts[2]}';

      await expectLater(verify(tampered), refused());
    });

    test('signed with another key', () async {
      final stranger = await ConfigSigner.create();
      final raw = await stranger.sign(ConfigSigner.payload());

      await expectLater(verify(raw), refused());
    });

    test('an algorithm other than EdDSA', () async {
      for (final algorithm in ['none', 'HS256']) {
        final raw = await signer.sign(
          ConfigSigner.payload(),
          algorithm: algorithm,
        );
        await expectLater(verify(raw), refused());
      }
    });

    test('an unknown key ID', () async {
      final raw = await signer.sign(ConfigSigner.payload(), kid: 'other');
      await expectLater(verify(raw), refused());
    });

    test('issued to another install or another phone', () async {
      final raw = await signer.sign(ConfigSigner.payload());

      await expectLater(verify(raw, appId: 'another-install'), refused());
      await expectLater(verify(raw, deviceId: 'another-phone'), refused());
    });

    test('a wrong issuer, version or platform', () async {
      for (final change in [
        {'iss': 'someone'},
        {'configVersion': 2},
        {'platform': 'WINDOWS'},
      ]) {
        final raw = await signer.sign(ConfigSigner.payload(change));
        await expectLater(verify(raw), refused());
      }
    });

    test('a missing name or a plain http backend', () async {
      for (final change in <Map<String, Object?>>[
        {'creditUnionName': null},
        {'backendBaseUrl': 'http://api.tarkwacu.com'},
        {'backendBaseUrl': 'not a url'},
      ]) {
        final raw = await signer.sign(ConfigSigner.payload(change));
        await expectLater(verify(raw), refused());
      }
    });

    test('anything that is not a compact JWS', () async {
      for (final raw in ['', 'a.b', 'not.base64!.sig', 'a.b.c.d']) {
        await expectLater(verify(raw), refused());
      }
    });

    test('every config, when the build has no key', () async {
      final unkeyed = ConfigVerifier(keyId: ConfigSigner.keyId, publicKey: []);
      final raw = await signer.sign(ConfigSigner.payload());

      await expectLater(
        unkeyed.verify(
          raw,
          appId: ConfigSigner.appId,
          deviceId: ConfigSigner.deviceId,
        ),
        refused(),
      );
    });
  });

  test('plain http is allowed only when the build allows it (debug)',
      () async {
    final debugVerifier = ConfigVerifier(
      keyId: ConfigSigner.keyId,
      publicKey: signer.publicKey,
      allowHttp: true,
    );
    final raw = await signer.sign(
      ConfigSigner.payload({'backendBaseUrl': 'http://10.0.2.2:8080'}),
    );

    final config = await debugVerifier.verify(
      raw,
      appId: ConfigSigner.appId,
      deviceId: ConfigSigner.deviceId,
    );

    expect(config.backendBaseUrl, 'http://10.0.2.2:8080');
  });
}
