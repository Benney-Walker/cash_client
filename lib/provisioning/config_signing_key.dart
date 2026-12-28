import 'dart:convert';

import '../config/app_config.dart';

/// The company's Ed25519 public key, passed when the app is built (Ben,
/// 28 Dec 2026) with `--dart-define=CONFIG_PUBLIC_KEY=...` (see
/// [AppConfig]). The app checks every config against it and never fetches a
/// key at runtime, because a fake server could send its own.
abstract final class ConfigSigningKey {
  static const keyId = AppConfig.configKeyId;

  static const _rawKeyLength = 32;

  // The DER header an X.509 SubjectPublicKeyInfo puts before a raw Ed25519
  // key (RFC 8410). The company backend keeps its key in this form.
  static const _x509Ed25519Header = [
    0x30, 0x2a, 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70, 0x03, 0x21, 0x00,
  ];

  /// The raw 32-byte key from this build, or null when the build has none
  /// or it isn't a valid Ed25519 public key.
  static List<int>? rawKey() => decodePublicKey(AppConfig.configPublicKey);

  static bool get isConfigured => rawKey() != null;

  /// Reads [text] as base64 of either the raw 32-byte key or its X.509
  /// form. Null for anything else.
  static List<int>? decodePublicKey(String text) {
    final List<int> bytes;
    try {
      bytes = base64.decode(text.trim());
    } on FormatException {
      return null;
    }
    if (bytes.length == _rawKeyLength) {
      return bytes;
    }
    final headerLength = _x509Ed25519Header.length;
    if (bytes.length != headerLength + _rawKeyLength) {
      return null;
    }
    for (var i = 0; i < headerLength; i++) {
      if (bytes[i] != _x509Ed25519Header[i]) {
        return null;
      }
    }
    return bytes.sublist(headerLength);
  }
}
