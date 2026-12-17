import 'package:flutter/material.dart';

import '../app_services.dart';
import '../auth/session_manager.dart';
import '../settings/app_info.dart';
import '../settings/theme_controller.dart';
import 'auth_gate_state.dart';

/// Shows the login screen or the signed-in app, and switches between them
/// whenever the session changes, including when the backend ends it.
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.sessions,
    required this.theme,
    required this.appInfo,
    required this.services,
  });

  final SessionManager sessions;
  final ThemeController theme;
  final AppInfo appInfo;
  final AppServices services;

  @override
  State<AuthGate> createState() => AuthGateState();
}
