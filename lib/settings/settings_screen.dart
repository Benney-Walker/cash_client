import 'package:flutter/material.dart';

import '../common/brand_header.dart';
import '../common/initials_avatar.dart';
import '../common/names.dart';
import '../location/location_tracker.dart';
import '../outbox/outbox.dart';
import '../theme/app_brand.dart';
import '../theme/app_colors.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';
import 'app_info.dart';
import 'theme_controller.dart';

part 'settings_screen_group.dart';
part 'settings_screen_profile_header.dart';
part 'settings_screen_row.dart';
part 'settings_screen_theme_sheet.dart';

/// Settings, design A "grouped list" (Ben, 29 Dec 2026): the collector in
/// the header band, then rounded groups of rows: Your work (credit union,
/// location, payments waiting to send), Display (theme, in a chooser) and
/// About (version), with Sign out apart at the bottom, outlined in red.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.theme,
    required this.staffId,
    required this.staffName,
    required this.appInfo,
    required this.onSignOut,
    this.roleName = 'Collector',
    this.location,
    this.outbox,
  });

  final ThemeController theme;
  final String staffId;

  /// As the backend returns it, which is upper case.
  final String staffName;

  /// The credit union and the version.
  final AppInfo appInfo;
  final VoidCallback onSignOut;

  /// "Collector", "Agent" or "Manager", under the name.
  final String roleName;

  /// For the Location row; left out where there's none (tests).
  final LocationTracker? location;

  /// For the Waiting to send row; left out where there's none (tests).
  final Outbox? outbox;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);
    final location = this.location;
    final outbox = this.outbox;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _ProfileHeader(
              staffId: staffId,
              staffName: staffName,
              roleName: roleName,
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pagePadding - 4,
                20,
                AppTheme.pagePadding - 4,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SettingsGroup(
                    label: 'Your work',
                    rows: [
                      if (appInfo.creditUnionName.isNotEmpty)
                        _SettingsRow(
                          icon: Icons.account_balance_outlined,
                          label: 'Credit union',
                          value: appInfo.creditUnionName,
                          valueKey: const Key('settings.creditUnion'),
                        ),
                      if (location != null)
                        ListenableBuilder(
                          listenable: location,
                          builder: (context, _) => _SettingsRow(
                            icon: Icons.location_on_outlined,
                            label: 'Location',
                            value: location.isOff
                                ? 'Off'
                                : location.isTracking
                                    ? 'Recording'
                                    : 'On',
                            valueKey: const Key('settings.location'),
                            valueColor: location.isOff
                                ? status.danger
                                : status.success,
                          ),
                        ),
                      if (outbox != null)
                        ListenableBuilder(
                          listenable: outbox,
                          builder: (context, _) => _SettingsRow(
                            icon: Icons.outbox_outlined,
                            label: 'Waiting to send',
                            value: _waitingLabel(outbox),
                            valueKey: const Key('settings.waiting'),
                            valueColor: outbox.refused.isEmpty
                                ? null
                                : status.danger,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _SettingsGroup(
                    label: 'Display',
                    rows: [
                      ListenableBuilder(
                        listenable: theme,
                        builder: (context, _) => _SettingsRow(
                          key: const Key('settings.theme'),
                          icon: Icons.contrast,
                          label: 'Theme',
                          value: _ThemeSheet.name(theme.mode),
                          valueKey: const Key('settings.themeName'),
                          onTap: () => _chooseTheme(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _SettingsGroup(
                    label: 'About',
                    rows: [
                      _SettingsRow(
                        icon: Icons.info_outline,
                        label: 'Version',
                        value: appInfo.versionLabel,
                        valueKey: const Key('settings.version'),
                      ),
                    ],
                  ),
                  // Small and to the right, under the version (Ben, design
                  // A, 29 Dec 2026).
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 6, 0),
                    child: Text(
                      'Powered by Bynex Labs',
                      key: const Key('settings.poweredBy'),
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: 28),
                  OutlinedButton(
                    key: const Key('settings.signOut'),
                    onPressed: onSignOut,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: status.danger,
                      side: BorderSide(color: status.danger, width: 1.5),
                    ),
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// "All sent" with none; how many otherwise, with refused ones named.
  static String _waitingLabel(Outbox outbox) {
    final refused = outbox.refused.length;
    final total = outbox.items.length;
    if (total == 0) {
      return 'All sent';
    }
    return refused == 0 ? '$total' : '$total · $refused refused';
  }

  void _chooseTheme(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      // As tall as its three choices need, not Android's half-screen cap.
      isScrollControlled: true,
      builder: (_) => _ThemeSheet(theme: theme),
    );
  }
}
