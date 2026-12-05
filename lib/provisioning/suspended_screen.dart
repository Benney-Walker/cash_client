import 'package:flutter/material.dart';

import '../settings/app_info.dart';
import 'provisioning_controller.dart';
import 'suspended_screen_state.dart';

/// Shown while Bynex Labs has suspended the credit union, design X1 (owner
/// decision, 5 December 2026): the sign-in wash with the credit union's
/// name, and a glass card saying access is suspended, how many payments
/// are waiting on the phone, and Try again. The collector is signed out;
/// when access is back the app returns to sign-in.
class SuspendedScreen extends StatefulWidget {
  const SuspendedScreen({
    super.key,
    required this.controller,
    required this.appInfo,
  });

  final ProvisioningController controller;

  /// For the version line in the corner.
  final AppInfo appInfo;

  @override
  State<SuspendedScreen> createState() => SuspendedScreenState();
}
