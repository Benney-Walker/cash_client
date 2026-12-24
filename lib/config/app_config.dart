/// Build-time settings, passed with `--dart-define`.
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
}
