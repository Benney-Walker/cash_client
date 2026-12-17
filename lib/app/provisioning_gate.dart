import 'package:flutter/material.dart';

import '../provisioning/credit_union_config.dart';
import '../provisioning/provisioning_controller.dart';
import '../settings/app_info.dart';
import '../settings/theme_controller.dart';
import 'credit_union_runtime.dart';
import 'provisioning_gate_state.dart';

/// The app's first screen: the setup screen until the phone is set up for a
/// credit union, then that credit union's app (project doc "New feature",
/// API spec section 8).
class ProvisioningGate extends StatefulWidget {
  const ProvisioningGate({
    super.key,
    required this.controller,
    required this.theme,
    required this.appInfo,
    required this.startRuntime,
    required this.clearStoredSession,
  });

  final ProvisioningController controller;
  final ThemeController theme;
  final AppInfo appInfo;
  final Future<CreditUnionRuntime> Function(CreditUnionConfig config)
      startRuntime;

  /// Forgets the stored sign-in, for a suspension met while no credit
  /// union's app is open.
  final Future<void> Function() clearStoredSession;

  @override
  State<ProvisioningGate> createState() => ProvisioningGateState();
}
