import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/glass_card.dart';
import '../common/glass_label.dart';
import '../common/gradient_button.dart';
import '../common/gradient_wash.dart';
import '../settings/app_info.dart';
import '../theme/app_gradients.dart';
import '../theme/app_status_colors.dart';
import 'session_manager.dart';
import 'shield_illustration.dart';
import 'sign_in.dart';

part 'login_screen_state.dart';
part 'login_screen_banner.dart';

/// Sign-in, design option 2 ("glass card"): the pale gradient wash fills
/// the screen, with the shield and app name at the top and the form in a
/// frosted card.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.sessions, required this.appInfo});

  /// Signing in through this updates the session, which takes the app past
  /// this screen.
  final SessionManager sessions;

  /// For the version line in the corner.
  final AppInfo appInfo;

  /// Colour for a field's validation message, which sits on the glass card
  /// rather than on a solid surface. In dark mode no red is readable there
  /// (where the card crosses the teal glow, even the palest error tone is
  /// about 3.4:1), so the message uses the card's white text; the field's
  /// red border still marks the error. Checked in the contrast tests.
  static Color fieldErrorColor(ThemeData theme) =>
      theme.brightness == Brightness.dark
          ? theme.extension<AppGradients>()!.panelText
          : theme.colorScheme.error;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
