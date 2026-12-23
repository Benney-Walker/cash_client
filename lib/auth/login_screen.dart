import 'package:flutter/material.dart';

import '../common/app_mark.dart';
import '../common/brand_header.dart';
import '../common/primary_button.dart';
import '../common/form_body_padding.dart';
import '../settings/app_info.dart';
import '../theme/app_brand.dart';
import '../theme/app_status_colors.dart';
import 'session_manager.dart';
import 'sign_in.dart';

part 'login_screen_state.dart';
part 'login_screen_banner.dart';

/// Sign-in, design A ("big header", owner 2026-12-14): the app mark,
/// "Sign in" and the credit union in the yellow/black header; the form, the
/// Sign in button and the version line on the page.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.sessions, required this.appInfo});

  /// Signing in through this updates the session, which takes the app past
  /// this screen.
  final SessionManager sessions;

  /// For the version line in the corner.
  final AppInfo appInfo;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
