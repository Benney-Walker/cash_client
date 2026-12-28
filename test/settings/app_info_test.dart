import 'package:cash_client/settings/app_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AppInfo info({
    String version = '1.2.0',
    String buildNumber = '7',
    String apiBaseUrl = 'https://api.test.example',
  }) =>
      AppInfo(
        version: version,
        buildNumber: buildNumber,
        apiBaseUrl: apiBaseUrl,
      );

  test('shows the version with its build number', () {
    expect(info().versionLabel, '1.2.0 (build 7)');
  });

  test('leaves out a missing build number', () {
    expect(info(buildNumber: '').versionLabel, '1.2.0');
  });

  test('says Unknown when the version could not be read', () {
    expect(info(version: '', buildNumber: '').versionLabel, 'Unknown');
  });

  test('shows the server address, or says it is not set', () {
    expect(info().serverLabel, 'https://api.test.example');
    expect(info(apiBaseUrl: '').serverLabel, 'Not set for this build');
  });

  group('password reset link', () {
    const app = AppInfo(
      version: '1.0.0',
      buildNumber: '1',
      passwordResetUrl: 'https://reset.tarkwacu.com/password-reset',
    );

    test('adds the typed staff ID', () {
      expect(app.passwordResetLink(staffId: ' 900102 ').toString(),
          'https://reset.tarkwacu.com/password-reset?staffId=900102');
    });

    test('without a staff ID, the address as it is', () {
      expect(app.passwordResetLink(staffId: '').toString(),
          'https://reset.tarkwacu.com/password-reset');
    });

    test('keeps a query the address already has', () {
      const withQuery = AppInfo(
        version: '1.0.0',
        buildNumber: '1',
        passwordResetUrl: 'https://reset.example.com/?lang=en',
      );
      expect(withQuery.passwordResetLink(staffId: '900102').toString(),
          'https://reset.example.com/?lang=en&staffId=900102');
    });

    test('none without a reset website', () {
      const none = AppInfo(version: '1.0.0', buildNumber: '1');
      expect(none.passwordResetLink(staffId: '900102'), isNull);
    });
  });
}
