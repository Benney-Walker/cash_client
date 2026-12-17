import 'package:flutter/material.dart';

import 'auth_gate.dart';
import 'credit_union_host.dart';
import 'credit_union_runtime.dart';

/// [CreditUnionHost]'s state: owns the runtime while it's on screen.
class CreditUnionHostState extends State<CreditUnionHost> {
  static const _startFailedMessage =
      "The app couldn't open. Restart it, and contact your office if it "
      'keeps happening.';

  CreditUnionRuntime? _runtime;
  Object? _startError;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final runtime = await widget.startRuntime(widget.config);
      if (!mounted) {
        await runtime.close();
        return;
      }
      setState(() => _runtime = runtime);
      widget.onRuntimeChanged(runtime);
    } catch (error) {
      debugPrint('Runtime failed to start: $error');
      if (mounted) {
        setState(() => _startError = error);
      }
    }
  }

  @override
  void dispose() {
    final runtime = _runtime;
    _runtime = null;
    widget.onRuntimeChanged(null);
    // The screens using it were disposed before this.
    runtime?.close().catchError(
          (Object error) => debugPrint('Runtime failed to close: $error'),
        );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final runtime = _runtime;
    if (runtime != null) {
      return AuthGate(
        sessions: runtime.sessions,
        theme: widget.theme,
        appInfo: runtime.appInfo,
        services: runtime.services,
      );
    }
    if (_startError != null) {
      return const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(_startFailedMessage, textAlign: TextAlign.center),
          ),
        ),
      );
    }
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
