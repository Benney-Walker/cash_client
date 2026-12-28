import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import 'company_backend.dart';
import 'config_rejected.dart';
import 'config_signing_key.dart';
import 'credit_union_config.dart';

/// Checks a signed config from the company backend (API spec section 6)
/// before it's stored and at every start: a compact JWS signed with
/// Ed25519, issued to this install on this phone.
class ConfigVerifier {
  ConfigVerifier({
    required this._keyId,
    required List<int> publicKey,
    this.allowHttp = false,
  })  : _publicKey = SimplePublicKey(publicKey, type: KeyPairType.ed25519);

  /// The key shipped in this build. Plain `http://` backends are accepted
  /// only in debug builds, for local testing.
  factory ConfigVerifier.shipped() => ConfigVerifier(
        keyId: ConfigSigningKey.keyId,
        publicKey: ConfigSigningKey.rawKey() ?? const <int>[],
        allowHttp: kDebugMode,
      );

  static const _algorithm = 'EdDSA';
  static const _issuer = 'bynexlabs';
  static const _supportedVersion = 1;
  static const _signatureLength = 64;
  static const _publicKeyLength = 32;
  static const _partCount = 3;

  final String _keyId;
  final SimplePublicKey _publicKey;

  final bool allowHttp;

  final _ed25519 = Ed25519();

  /// The checked config, or [ConfigRejected] if any check fails.
  Future<CreditUnionConfig> verify(
    String raw, {
    required String appId,
    required String deviceId,
  }) async {
    final parts = raw.split('.');
    if (parts.length != _partCount) {
      throw const ConfigRejected('not a compact JWS');
    }
    final header = _decodeJson(parts[0]);
    _checkHeader(header);
    await _checkSignature(parts);
    final payload = _decodeJson(parts[1]);
    _checkClaims(payload, appId: appId, deviceId: deviceId);
    return CreditUnionConfig(
      raw: raw,
      creditUnionId: _requiredText(payload, 'creditUnionId'),
      creditUnionName: _requiredText(payload, 'creditUnionName'),
      backendBaseUrl: _backendBaseUrl(payload),
      passwordResetUrl: _passwordResetUrl(payload),
    );
  }

  void _checkHeader(Map<String, dynamic> header) {
    // Only EdDSA: "none" and HMAC algorithms would let anyone forge one.
    if (header['alg'] != _algorithm) {
      throw const ConfigRejected('algorithm is not EdDSA');
    }
    if (header['kid'] != _keyId) {
      throw const ConfigRejected('signed with an unknown key');
    }
  }

  Future<void> _checkSignature(List<String> parts) async {
    if (_publicKey.bytes.length != _publicKeyLength) {
      throw const ConfigRejected('no signing key in this build');
    }
    final signature = _decodeBytes(parts[2]);
    if (signature.length != _signatureLength) {
      throw const ConfigRejected('signature has the wrong length');
    }
    final signedText = ascii.encode('${parts[0]}.${parts[1]}');
    final isValid = await _ed25519.verify(
      signedText,
      signature: Signature(signature, publicKey: _publicKey),
    );
    if (!isValid) {
      throw const ConfigRejected('signature does not match');
    }
  }

  void _checkClaims(
    Map<String, dynamic> payload, {
    required String appId,
    required String deviceId,
  }) {
    if (payload['iss'] != _issuer) {
      throw const ConfigRejected('wrong issuer');
    }
    if (payload['configVersion'] != _supportedVersion) {
      throw const ConfigRejected('unknown config version');
    }
    // Stops a config copied from another install or another phone.
    if (payload['appId'] != appId) {
      throw const ConfigRejected('issued to another install');
    }
    if (payload['deviceId'] != deviceId) {
      throw const ConfigRejected('issued to another device');
    }
    if (payload['platform'] != CompanyBackend.platform) {
      throw const ConfigRejected('issued to another platform');
    }
  }

  String _backendBaseUrl(Map<String, dynamic> payload) {
    final text = _requiredText(payload, 'backendBaseUrl');
    final url = Uri.tryParse(text);
    final isSecure = url?.scheme == 'https';
    final isAllowedPlain = allowHttp && url?.scheme == 'http';
    if (url == null || url.host.isEmpty || !(isSecure || isAllowedPlain)) {
      throw const ConfigRejected('backend address is not https');
    }
    return text.endsWith('/') ? text.substring(0, text.length - 1) : text;
  }

  /// The optional reset website: `https://` (plain `http://` only where
  /// [allowHttp]) with a host, else null. An unusable address counts as
  /// none, as in the desktop app.
  String? _passwordResetUrl(Map<String, dynamic> payload) {
    final text = payload['passwordResetUrl'];
    if (text is! String) {
      return null;
    }
    final url = Uri.tryParse(text.trim());
    final isSecure = url?.scheme == 'https';
    final isAllowedPlain = allowHttp && url?.scheme == 'http';
    if (url == null || url.host.isEmpty || !(isSecure || isAllowedPlain)) {
      return null;
    }
    return url.toString();
  }

  static String _requiredText(Map<String, dynamic> payload, String claim) {
    final value = payload[claim];
    if (value is! String || value.trim().isEmpty) {
      throw ConfigRejected('missing $claim');
    }
    return value;
  }

  static Map<String, dynamic> _decodeJson(String part) {
    try {
      final json = jsonDecode(utf8.decode(_decodeBytes(part)));
      if (json is Map<String, dynamic>) {
        return json;
      }
    } on FormatException {
      throw const ConfigRejected('part is not JSON');
    }
    throw const ConfigRejected('part is not a JSON object');
  }

  static List<int> _decodeBytes(String part) {
    try {
      return base64Url.decode(base64Url.normalize(part));
    } on FormatException {
      throw const ConfigRejected('part is not base64url');
    }
  }
}
