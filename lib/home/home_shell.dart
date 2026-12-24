import 'package:flutter/material.dart';

import '../app_services.dart';
import '../auth/auth_session.dart';
import '../collector/correct_payment.dart';
import '../collector/payment_flow.dart';
import '../outbox/outbox_screen.dart';
import '../submission/submit_day_screen.dart';
import '../settings/app_info.dart';
import '../settings/settings_screen.dart';
import '../settings/theme_controller.dart';
import 'history_screen.dart';
import 'home_screen.dart';

part 'home_shell_state.dart';

/// The signed-in app: Home, History and Settings behind a bottom bar.
///
/// The tabs are kept alive in an [IndexedStack], so switching tabs doesn't
/// lose a tab's scroll position.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.session,
    required this.theme,
    required this.appInfo,
    required this.services,
    required this.onSignOut,
  });

  final AuthSession session;
  final ThemeController theme;
  final AppInfo appInfo;
  final AppServices services;
  final VoidCallback onSignOut;

  @override
  State<HomeShell> createState() => _HomeShellState();
}
