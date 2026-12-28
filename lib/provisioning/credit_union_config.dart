import 'package:flutter/foundation.dart';

/// A credit union's signed config after it passed every check
/// (`ConfigVerifier`): which credit union this phone belongs to and where
/// its backend is.
@immutable
class CreditUnionConfig {
  const CreditUnionConfig({
    required this.raw,
    required this.creditUnionId,
    required this.creditUnionName,
    required this.backendBaseUrl,
    this.passwordResetUrl,
  });

  /// A config for a developer build pointed straight at a backend with
  /// `--dart-define=API_BASE_URL=...`, which skips setup.
  const CreditUnionConfig.development(String backendBaseUrl)
      : this(
          raw: '',
          creditUnionId: developmentId,
          creditUnionName: developmentName,
          backendBaseUrl: backendBaseUrl,
        );

  static const developmentId = 'development';
  static const developmentName = 'Development build';

  /// The pre-setup database, which a developer build keeps using and the
  /// first real setup adopts.
  static const legacyDatabaseFileName = 'cash_client.db';

  /// The signed config exactly as the company backend sent it, kept so it
  /// can be checked again at every start and sent back for the status
  /// check. Empty for a development build.
  final String raw;

  final String creditUnionId;

  /// Shown wherever the credit union's name appears.
  final String creditUnionName;

  /// The credit union's backend, without a trailing slash.
  final String backendBaseUrl;

  /// The credit union's password reset website, from the config's optional
  /// `passwordResetUrl` claim. Null when the config has none or it isn't a
  /// usable address; the config works either way.
  final String? passwordResetUrl;

  bool get isDevelopment => creditUnionId == developmentId;

  /// Each credit union's payments, members and points live in their own
  /// database, so a phone moved to another credit union never sends them
  /// there (owner decision, 4 December 2026).
  String get databaseFileName => isDevelopment
      ? legacyDatabaseFileName
      : 'cash_client_$creditUnionId.db';
}
