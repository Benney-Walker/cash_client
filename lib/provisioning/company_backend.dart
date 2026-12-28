import '../config/app_config.dart';

/// The company (Bynex Labs) backend, which tells each installed app which
/// credit union's backend to use.
///
/// Its address is passed when the app is built (Ben, 28 Dec 2026), with
/// `--dart-define=COMPANY_BACKEND_URL=...` (see [AppConfig]), so one build
/// serves every credit union. A build without it shows the setup screen
/// with an explanation instead of trying to set up.
abstract final class CompanyBackend {
  static const baseUrl = AppConfig.companyBackendUrl;

  /// Every device endpoint sits under this path.
  static const apiPath = '/api/v1';

  /// How this app names its platform to the company backend.
  static const platform = 'ANDROID';

  static bool get isConfigured => baseUrl.isNotEmpty;
}
