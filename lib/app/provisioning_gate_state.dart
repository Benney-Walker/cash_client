import 'package:flutter/material.dart';

import '../provisioning/credit_union_config.dart';
import '../provisioning/provisioning_stage.dart';
import '../provisioning/setup_screen.dart';
import '../provisioning/status_check_schedule.dart';
import '../provisioning/suspended_screen.dart';
import 'credit_union_host.dart';
import 'credit_union_runtime.dart';
import 'provisioning_gate.dart';

/// [ProvisioningGate]'s state: follows the controller, runs the status
/// check schedule, and signs the collector out when Bynex Labs releases
/// the phone or suspends the credit union.
class ProvisioningGateState extends State<ProvisioningGate> {
  CreditUnionRuntime? _runtime;
  late final StatusCheckSchedule _schedule;

  @override
  void initState() {
    super.initState();
    widget.controller
      ..onReleased = _onReleased
      ..onSuspended = _onSuspended;
    _schedule = StatusCheckSchedule(widget.controller)..start();
  }

  @override
  void dispose() {
    _schedule.stop();
    widget.controller
      ..onReleased = null
      ..onSuspended = null;
    super.dispose();
  }

  /// Signs the collector out of the released credit union. Its payments
  /// stay in its own database (owner decision, 4 December 2026); the count
  /// goes on the setup screen.
  Future<int> _onReleased(CreditUnionConfig released) async {
    final runtime = _runtimeFor(released);
    if (runtime == null) {
      return 0;
    }
    final kept = await runtime.unsentPayments();
    await runtime.sessions.signOut();
    return kept;
  }

  /// Signs the collector out of the suspended credit union at once
  /// (company backend doc, Part 3.4). Its payments wait on the phone; the
  /// count goes on the suspended screen. Without an open app, the stored
  /// session is cleared so access coming back means signing in again.
  Future<int?> _onSuspended(CreditUnionConfig suspended) async {
    final runtime = _runtimeFor(suspended);
    if (runtime == null) {
      await widget.clearStoredSession();
      return null;
    }
    final waiting = await runtime.unsentPayments();
    await runtime.sessions.signOut();
    return waiting;
  }

  CreditUnionRuntime? _runtimeFor(CreditUnionConfig config) {
    final runtime = _runtime;
    if (runtime == null ||
        runtime.config.creditUnionId != config.creditUnionId) {
      return null;
    }
    return runtime;
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final config = controller.config;
        switch (controller.stage) {
          case ProvisioningStage.ready when config != null:
            return CreditUnionHost(
              // A different or updated config means a fresh runtime.
              key: ValueKey('${config.creditUnionId}|${config.raw}'),
              config: config,
              theme: widget.theme,
              startRuntime: widget.startRuntime,
              onRuntimeChanged: (runtime) => _runtime = runtime,
            );
          case ProvisioningStage.suspended:
            return SuspendedScreen(
              controller: controller,
              appInfo: widget.appInfo,
            );
          case ProvisioningStage.setup:
            return SetupScreen(controller: controller, appInfo: widget.appInfo);
          case ProvisioningStage.ready:
          case ProvisioningStage.loading:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
        }
      },
    );
  }
}
