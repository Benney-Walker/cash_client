/// The company's Ed25519 public key, shipped in the build (owner decision,
/// 4 December 2026). The app checks every config against it and never
/// fetches a key at runtime, because a fake server could send its own.
///
/// Copy the values once from the company backend's
/// `GET /api/v1/provisioning/public-key` (`keyId` and `publicKeyRawBase64`).
abstract final class ConfigSigningKey {
  static const keyId = 'bynex-config-1';

  /// The 32-byte raw key, base64. Empty until Bynex Labs generates the
  /// production key pair; without it no config can be accepted.
  static const rawBase64 = '';

  static bool get isConfigured => rawBase64.isNotEmpty;
}
