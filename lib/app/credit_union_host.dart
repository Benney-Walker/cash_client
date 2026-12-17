import 'package:flutter/material.dart';

import '../provisioning/credit_union_config.dart';
import '../settings/theme_controller.dart';
import 'credit_union_host_state.dart';
import 'credit_union_runtime.dart';

/// Starts the [CreditUnionRuntime] for [config], then shows the sign-in or
/// the signed-in app for that credit union. A new config (another credit
/// union, or an updated one) gets a new host, which closes the old runtime.
class CreditUnionHost extends StatefulWidget {
  const CreditUnionHost({
    super.key,
    required this.config,
    required this.theme,
    required this.startRuntime,
    required this.onRuntimeChanged,
  });

  final CreditUnionConfig config;
  final ThemeController theme;
  final Future<CreditUnionRuntime> Function(CreditUnionConfig config)
      startRuntime;

  /// Told about the running runtime (and null once it's closed), so a
  /// release can sign its collector out.
  final ValueChanged<CreditUnionRuntime?> onRuntimeChanged;

  @override
  State<CreditUnionHost> createState() => CreditUnionHostState();
}
