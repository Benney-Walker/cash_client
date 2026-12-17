import 'package:flutter/material.dart';

import '../settings/app_info.dart';
import 'provisioning_controller.dart';
import 'setup_screen_state.dart';

/// Setting up this phone for a credit union, design M1 (owner decision, 4
/// December 2026): one step, laid out like sign-in (owner 2026-12-14): the
/// header band, then the setup code the credit union was given, with a
/// warning that the phone will work only with that credit union and only
/// Bynex Labs can change it.
/// Once the code is accepted the app opens that credit union's sign-in.
class SetupScreen extends StatefulWidget {
  const SetupScreen({
    super.key,
    required this.controller,
    required this.appInfo,
  });

  final ProvisioningController controller;

  /// For the version line in the corner.
  final AppInfo appInfo;

  @override
  State<SetupScreen> createState() => SetupScreenState();
}
