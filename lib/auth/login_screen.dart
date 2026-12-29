import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../common/app_mark.dart';
import '../common/brand_header.dart';
import '../common/primary_button.dart';
import '../settings/app_info.dart';
import '../theme/app_brand.dart';
import '../theme/app_theme.dart';
import 'session_manager.dart';
import 'sign_in.dart';

part 'login_screen_state.dart';
part 'login_screen_brand.dart';
part 'login_screen_header.dart';
part 'login_screen_header_message.dart';

/// Sign-in, design A ("big header", owner 2026-12-14): the app mark,
/// "Sign in" and the credit union in the yellow/black header; the form, the
/// Sign in button and the version line on the page.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.sessions,
    required this.appInfo,
    this.openLink = openInBrowser,
  });

  /// Signing in through this updates the session, which takes the app past
  /// this screen.
  final SessionManager sessions;

  /// For the version line, the credit union's name and its password reset
  /// website.
  final AppInfo appInfo;

  /// Opens "Forgot password?"'s link; false when nothing could open it.
  final Future<bool> Function(Uri link) openLink;

  /// The phone's browser, outside the app.
  static Future<bool> openInBrowser(Uri link) =>
      launchUrl(link, mode: LaunchMode.externalApplication);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
