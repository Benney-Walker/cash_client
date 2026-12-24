/// The company (Bynex Labs) backend, which tells each installed app which
/// credit union's backend to use (project doc "New feature", 4 December
/// 2026).
///
/// The address is kept in the source (owner decision, 4 December 2026), so
/// one build serves every credit union. A developer can point a build at a
/// local company backend with
/// `--dart-define=COMPANY_BACKEND_URL=http://10.0.2.2:8080`.
abstract final class CompanyBackend {
  /// The production address. Empty until Bynex Labs gives it; a build
  /// without an address shows the setup screen with an explanation instead
  /// of trying to set up.
  static const _productionUrl = '';

  static const baseUrl = String.fromEnvironment(
    'COMPANY_BACKEND_URL',
    defaultValue: _productionUrl,
  );

  /// Every device endpoint sits under this path (Part D.4).
  static const apiPath = '/api/v1';

  /// How this app names its platform to the company backend.
  static const platform = 'ANDROID';

  static bool get isConfigured => baseUrl.isNotEmpty;
}
