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
    this.passwordResetUrl,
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
    String? passwordResetUrl,
  }) =>
      AppInfo(
        version: version,
        buildNumber: buildNumber,
        apiBaseUrl: backendBaseUrl,
        creditUnionName: name,
        passwordResetUrl: passwordResetUrl,
      );

  final String version;
  final String buildNumber;
  final String apiBaseUrl;

  /// From the signed config; empty before setup.
  final String creditUnionName;

  /// The credit union's password reset website, from the signed config;
  /// null when it has none (and in developer builds).
  final String? passwordResetUrl;

  /// The reset website with `?staffId=` when one was typed, kept alongside
  /// any query the address already has. Null without a reset website.
  Uri? passwordResetLink({required String staffId}) {
    final address = passwordResetUrl;
    if (address == null) {
      return null;
    }
    final url = Uri.parse(address);
    final id = staffId.trim();
    if (id.isEmpty) {
      return url;
    }
    return url.replace(
      queryParameters: {...url.queryParameters, 'staffId': id},
    );
  }

  /// The version alone, for example "1.0.0": the part of pubspec.yaml's
  /// `version:` before the "+", which the build makes the app's version.
  /// No build number (Ben, 29 Dec 2026).
  String get versionLabel => version.isEmpty ? 'Unknown' : version;

  String get serverLabel =>
      apiBaseUrl.isEmpty ? 'Not set for this build' : apiBaseUrl;
}
