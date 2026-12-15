import 'package:flutter/material.dart';

import '../common/brand_header.dart';
import '../common/initials_avatar.dart';
import '../common/names.dart';
import '../theme/app_brand.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';
import 'app_info.dart';
import 'theme_controller.dart';

part 'settings_screen_profile_header.dart';
part 'settings_screen_appearance_card.dart';
part 'settings_screen_about_card.dart';

/// Settings, design A "profile in the header" (owner 2026-12-14): the
/// collector's initials, name and staff ID in the header band, then
/// Appearance, About and Sign out on the page.
///
/// There's no main action here, so no main button; Sign out is outlined in
/// red.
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
    final status = AppStatusColors.of(context);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _ProfileHeader(staffId: staffId, staffName: staffName),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pagePadding,
              22,
              AppTheme.pagePadding,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AppearanceCard(theme: theme),
                const SizedBox(height: 24),
                _AboutCard(appInfo: appInfo),
                const SizedBox(height: 32),
                OutlinedButton.icon(
                  key: const Key('settings.signOut'),
                  onPressed: onSignOut,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: status.danger,
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign out'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
