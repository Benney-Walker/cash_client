import 'dart:convert';

import 'package:cash_client/provisioning/config_signing_key.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = List<int>.generate(32, (i) => i + 1);
  const x509Header = [
    0x30, 0x2a, 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70, 0x03, 0x21, 0x00,
  ];

  test('takes the raw 32-byte key', () {
    expect(ConfigSigningKey.decodePublicKey(base64.encode(raw)), raw);
  });

  test("takes the X.509 form the company backend keeps, and strips its header",
      () {
    final x509 = base64.encode([...x509Header, ...raw]);

    expect(ConfigSigningKey.decodePublicKey(' $x509 '), raw);
  });

  test('refuses anything else', () {
    expect(ConfigSigningKey.decodePublicKey(''), isNull);
    expect(ConfigSigningKey.decodePublicKey('not base64!'), isNull);
    expect(ConfigSigningKey.decodePublicKey(base64.encode(raw.sublist(1))),
        isNull);
    final wrongHeader = [...x509Header]..[5] = 0x00;
    expect(
      ConfigSigningKey.decodePublicKey(base64.encode([...wrongHeader, ...raw])),
      isNull,
    );
  });

  test('a build without the key is not set up for phones', () {
    // Tests run without --dart-define, so there is no key.
    expect(ConfigSigningKey.isConfigured, isFalse);
  });
}
