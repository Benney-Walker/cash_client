import 'package:flutter/material.dart';

import '../auth/login_screen.dart';
import '../home/home_shell.dart';
import '../location/location_disclosure_screen.dart';
import 'auth_gate.dart';

/// [AuthGate]'s state: starts and stops the sync, location tracking and the
/// server keep-alive as the session changes.
class AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    widget.sessions.addListener(_onSessionChanged);
    widget.services.dayClosure.addListener(_updateTracking);
    widget.services.location
      ..startWatching()
      ..checkAccess();
    // In case the session was restored before this widget existed.
    if (!widget.sessions.isRestoring && widget.sessions.session != null) {
      widget.services.sync.start();
      widget.services.keepAlive?.start();
      widget.services.dayClosure.refresh(widget.services.collectorApi);
    }
    _updateTracking();
  }

  /// Location is tracked while a collector is signed in and their day isn't
  /// submitted (owner decisions 2026-11-23 and 2026-11-24). It stops at
  /// sign-out, when the backend ends the session (approval does), and when
  /// the day is submitted.
  void _updateTracking() {
    final sessions = widget.sessions;
    final services = widget.services;
    services.location.track(
      !sessions.isRestoring &&
          sessions.session != null &&
          !services.dayClosure.isClosed,
    );
  }

  @override
  void didUpdateWidget(AuthGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sessions != widget.sessions) {
      oldWidget.sessions.removeListener(_onSessionChanged);
      widget.sessions.addListener(_onSessionChanged);
    }
  }

  @override
  void dispose() {
    widget.sessions.removeListener(_onSessionChanged);
    widget.services.dayClosure.removeListener(_updateTracking);
    widget.services.location
      ..track(false)
      ..stopWatching();
    widget.services.sync.stop();
    widget.services.keepAlive?.stop();
    super.dispose();
  }

  void _onSessionChanged() {
    final services = widget.services;
    if (widget.sessions.isRestoring) {
      return;
    }
    _updateTracking();
    if (widget.sessions.session != null) {
      // Signed in: send anything waiting in the outbox, now and whenever a
      // chance comes up, and check whether today is already submitted.
      services.sync.start();
      // Keeps the server awake until sign-out, or until approval of the
      // day ends the session (Ben, 28 Dec 2026).
      services.keepAlive?.start();
      services.dayClosure.refresh(services.collectorApi);
      return;
    }
    // Signed out or ended by the backend. The outbox stays on the phone for
    // the collector's next sign-in (owner decision 2026-11-15), but nothing
    // is sent without a session.
    services.sync.stop();
    services.keepAlive?.stop();
    // Approval of the day's submission is what usually ends the session.
    services.dayClosure.clear();
    // The branch member list is personal data; it doesn't outlive the
    // session it was downloaded in.
    services.members.clear();
    // So are today's figures and payments.
    services.today.clear();
    // This widget is the bottom screen, so swapping it to the login screen
    // isn't enough when other screens (such as the payment screens) are
    // open on top. Close them, so a collector whose session ended can't
    // keep using a screen that's still showing.
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.sessions,
      builder: (context, _) {
        final sessions = widget.sessions;
        if (sessions.isRestoring) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final session = sessions.session;
        if (session == null) {
          return LoginScreen(sessions: sessions, appInfo: widget.appInfo);
        }
        final services = widget.services;
        return ListenableBuilder(
          listenable:
              Listenable.merge([services.location, services.dayClosure]),
          builder: (context, _) {
            // Design L1: before Android's prompt, say what's tracked and
            // why. Not needed once the day is submitted: tracking has
            // stopped and no more payments can be recorded.
            if (services.location.needsPermission &&
                !services.dayClosure.isClosed) {
              return LocationDisclosureScreen(
                tracker: services.location,
                onSignOut: sessions.signOut,
              );
            }
            return HomeShell(
              session: session,
              theme: widget.theme,
              appInfo: widget.appInfo,
              services: services,
              onSignOut: sessions.signOut,
            );
          },
        );
      },
    );
  }
}
