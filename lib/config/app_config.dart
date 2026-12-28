/// Build-time settings, passed with `--dart-define`.
///
/// A build that sets up phones needs the company (Bynex Labs) backend's
/// address and the public key it signs configs with:
///
/// ```
/// flutter build apk \
///   --dart-define=COMPANY_BACKEND_URL=https://company.example.com \
///   --dart-define=CONFIG_PUBLIC_KEY=<the company backend's CONFIG_SIGNING_PUBLIC_KEY>
/// ```
///
/// `API_BASE_URL` is for developers only: it points the build straight at
/// one credit union's backend and skips setup. Normal builds leave it out
/// and get the credit union's backend from the signed config
/// (`lib/provisioning/`).
///
/// ```
/// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
/// ```
///
/// `10.0.2.2` is how the Android emulator reaches the computer running it.
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// The company backend's address, without a trailing slash.
  static const companyBackendUrl = String.fromEnvironment('COMPANY_BACKEND_URL');

  /// The company's Ed25519 public key, base64: either the raw 32-byte key
  /// (`publicKeyRawBase64`) or the X.509 form the company backend keeps in
  /// `CONFIG_SIGNING_PUBLIC_KEY`.
  static const configPublicKey = String.fromEnvironment('CONFIG_PUBLIC_KEY');

  /// The key's ID, the `kid` the company backend puts in each config
  /// (its `CONFIG_SIGNING_KEY_ID`).
  static const configKeyId = String.fromEnvironment(
    'CONFIG_KEY_ID',
    defaultValue: 'bynex-config-1',
  );
}
