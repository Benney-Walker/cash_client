import 'package:flutter/material.dart';

import '../provisioning/credit_union_config.dart';
import '../provisioning/provisioning_stage.dart';
import '../provisioning/setup_screen.dart';
import 'credit_union_host.dart';
import 'credit_union_runtime.dart';
import 'provisioning_gate.dart';

/// [ProvisioningGate]'s state: follows the controller, and signs the
/// collector out when Bynex Labs releases the phone.
class ProvisioningGateState extends State<ProvisioningGate> {
  CreditUnionRuntime? _runtime;

  @override
  void initState() {
    super.initState();
    widget.controller.onReleased = _onReleased;
  }

  @override
  void dispose() {
    widget.controller.onReleased = null;
    super.dispose();
  }

  /// Signs the collector out of the released credit union. Its payments
  /// stay in its own database (owner decision, 4 December 2026); the count
  /// goes on the setup screen.
  Future<int> _onReleased(CreditUnionConfig released) async {
    final runtime = _runtime;
    if (runtime == null || runtime.config.creditUnionId != released.creditUnionId) {
      return 0;
    }
    final kept = await runtime.unsentPayments();
    await runtime.sessions.signOut();
    return kept;
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final config = controller.config;
        if (controller.stage == ProvisioningStage.ready && config != null) {
          return CreditUnionHost(
            // A different or updated config means a fresh runtime.
            key: ValueKey('${config.creditUnionId}|${config.raw}'),
            config: config,
            theme: widget.theme,
            startRuntime: widget.startRuntime,
            onRuntimeChanged: (runtime) => _runtime = runtime,
          );
        }
        if (controller.stage == ProvisioningStage.setup) {
          return SetupScreen(controller: controller, appInfo: widget.appInfo);
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
