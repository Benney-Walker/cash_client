import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The installed app's version (shown on the sign-in screen), and the
/// credit union this phone is set up for and its backend.
class AppInfo {
  const AppInfo({
    required this.version,
    required this.buildNumber,
    this.apiBaseUrl = '',
    this.creditUnionName = '',
  });

  /// Reads the version from the installed app, so it always matches the
  /// build rather than a value someone had to remember to update.
  static Future<AppInfo> load() async {
    String version = '';
    String buildNumber = '';
    try {
      final package = await PackageInfo.fromPlatform();
      version = package.version;
      buildNumber = package.buildNumber;
    } catch (error) {
      // Shown as "Unknown" rather than stopping the app from starting.
      debugPrint('App version unreadable: $error');
    }
    return AppInfo(version: version, buildNumber: buildNumber);
  }

  /// The same app, set up for a credit union.
  AppInfo forCreditUnion({
    required String name,
    required String backendBaseUrl,
  }) =>
      AppInfo(
        version: version,
        buildNumber: buildNumber,
        apiBaseUrl: backendBaseUrl,
        creditUnionName: name,
      );

  final String version;
  final String buildNumber;
  final String apiBaseUrl;

  /// From the signed config; empty before setup.
  final String creditUnionName;

  /// For example "1.0.0 (build 1)".
  String get versionLabel {
    if (version.isEmpty) {
      return 'Unknown';
    }
    if (buildNumber.isEmpty) {
      return version;
    }
    return '$version (build $buildNumber)';
  }

  String get serverLabel =>
      apiBaseUrl.isEmpty ? 'Not set for this build' : apiBaseUrl;
}
