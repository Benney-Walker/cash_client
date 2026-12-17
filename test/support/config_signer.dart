import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// Signs configs the way the company backend does (compact JWS, EdDSA),
/// with a key pair made for the test.
class ConfigSigner {
  ConfigSigner._(this._keyPair, this.publicKey);

  static const keyId = 'bynex-config-1';
  static const appId = '0f8fad5b-d9cb-469f-a165-70867728950e';
  static const deviceId = 'a1b2c3d4e5f60789';
  static const creditUnionId = '5e8a2b1c-7f3d-4a6e-9b0c-1d2e3f4a5b6c';
  static const creditUnionName = 'Tarkwa Credit Union';
  static const backendBaseUrl = 'https://api.tarkwacu.com';

  final SimpleKeyPair _keyPair;

  /// The raw 32-byte key, as shipped in the build.
  final List<int> publicKey;

  static Future<ConfigSigner> create() async {
    final keyPair = await Ed25519().newKeyPair();
    final publicKey = await keyPair.extractPublicKey();
    return ConfigSigner._(keyPair, publicKey.bytes);
  }

  /// The payload the company backend sends, with [changes] applied (a null
  /// value removes the claim).
  static Map<String, Object?> payload([Map<String, Object?> changes = const {}]) {
    final claims = <String, Object?>{
      'iss': 'bynexlabs',
      'sub': '9b2f6c1e-3d4a-4f5b-8c7d-0e1f2a3b4c5d',
      'appId': appId,
      'deviceId': deviceId,
      'platform': 'ANDROID',
      'creditUnionId': creditUnionId,
      'creditUnionName': creditUnionName,
      'backendBaseUrl': backendBaseUrl,
      'configVersion': 1,
      'iat': 1764838440,
    }..addAll(changes);
    claims.removeWhere((_, value) => value == null);
    return claims;
  }

  Future<String> sign(
    Map<String, Object?> payload, {
    String algorithm = 'EdDSA',
    String kid = keyId,
  }) async {
    final header = _part(jsonEncode({'kid': kid, 'alg': algorithm}));
    final body = _part(jsonEncode(payload));
    final signature = await Ed25519().sign(
      ascii.encode('$header.$body'),
      keyPair: _keyPair,
    );
    return '$header.$body.${base64Url.encode(signature.bytes).replaceAll('=', '')}';
  }

  static String _part(String json) =>
      base64Url.encode(utf8.encode(json)).replaceAll('=', '');
}
