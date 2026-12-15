import 'package:flutter/material.dart';

import '../settings/app_info.dart';
import 'provisioning_controller.dart';
import 'suspended_screen_state.dart';

/// Shown while Bynex Labs has suspended the credit union (owner decision,
/// 5 December 2026), design B "centred notice" (2026-12-14): a slim header
/// with the app mark and the credit union, then a red stop icon saying
/// access is suspended, how many payments are waiting on the phone, and
/// Try again. The collector is signed out;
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
