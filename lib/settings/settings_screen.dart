import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/glass_card.dart';
import '../common/initials_avatar.dart';
import '../common/names.dart';
import '../common/wash_header.dart';
import '../theme/app_gradients.dart';
import 'app_info.dart';
import 'theme_controller.dart';

part 'settings_screen_profile_header.dart';
part 'settings_screen_appearance_card.dart';
part 'settings_screen_about_card.dart';

/// Settings, design S1 ("profile header"): the wash header with the
/// collector's initials, name and staff ID on a glass card, then the
/// Appearance and About cards and Sign out on the plain page.
///
/// There's no primary action here, so no gradient button; Sign out is
/// outlined.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.theme,
    required this.staffId,
    required this.staffName,
    required this.appInfo,
    required this.onSignOut,
  });

  final ThemeController theme;
  final String staffId;

  /// As the backend returns it, which is upper case.
  final String staffName;

  /// For the About card.
  final AppInfo appInfo;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // The wash runs under the status bar, so its icons follow the wash.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            _ProfileHeader(staffId: staffId, staffName: staffName),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AppearanceCard(theme: theme),
                  const SizedBox(height: 12),
                  _AboutCard(appInfo: appInfo),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    key: const Key('settings.signOut'),
                    onPressed: onSignOut,
                    icon: const Icon(Icons.logout),
                    label: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
