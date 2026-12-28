import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:workmanager/workmanager.dart';

import 'app/cash_client_app.dart';
import 'app/credit_union_runtime.dart';
import 'app/provisioning_gate.dart';
import 'auth/device_id.dart';
import 'auth/session_store.dart';
import 'config/app_config.dart';
import 'provisioning/config_verifier.dart';
import 'provisioning/provisioning_api.dart';
import 'provisioning/provisioning_controller.dart';
import 'provisioning/secure_identity_store.dart';
import 'settings/app_info.dart';
import 'settings/theme_controller.dart';
import 'settings/theme_mode_store.dart';
import 'sync/background_sync.dart';
import 'sync/no_notifications.dart';
import 'sync/sync_platform.dart';

Future<void> main() async {
  // Secure storage and preferences use platform channels, which need the
  // binding first.
  WidgetsFlutterBinding.ensureInitialized();
  // The app draws behind the status and bottom bars (as Android 15 always
  // does), so they show its colours; each screen keeps its content clear.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Read the light/dark choice before the first frame so the app doesn't
  // open in one theme and switch to the other.
  final theme = ThemeController(PrefsThemeModeStore());
  await theme.load();
  final appInfo = await AppInfo.load();

  // Tapping a refused-payment notification opens the Outbox.
  final openOutbox = ValueNotifier<bool>(false);
  final notifications = await _notifications(() => openOutbox.value = true);

  // Sends the outbox while the app is closed.
  try {
    await Workmanager().initialize(backgroundSyncDispatcher);
  } catch (error) {
    // The app still syncs while it's open.
    debugPrint('Background sync unavailable: $error');
  }

  // Which credit union this phone belongs to, before the first frame, so a
  // phone that's set up doesn't flash the setup screen.
  final provisioning = ProvisioningController(
    store: SecureIdentityStore(),
    deviceIds: const AndroidDeviceId(),
    api: ProvisioningApi(),
    verifier: ConfigVerifier.shipped(),
    developmentBackendUrl: AppConfig.apiBaseUrl,
    isBuildConfigured: ProvisioningController.isShippedBuildConfigured,
  );
  await provisioning.start();

  runApp(CashClientApp(
    theme: theme,
    home: ProvisioningGate(
      controller: provisioning,
      theme: theme,
      appInfo: appInfo,
      startRuntime: (config) => CreditUnionRuntime.start(
        config: config,
        appInfo: appInfo,
        notifications: notifications,
        openOutbox: openOutbox,
        onServiceSuspended: provisioning.reportServiceSuspended,
      ),
      clearStoredSession: () => SecureSessionStore().clear(),
    ),
  ));
}

/// The notifications plugin, or a stand-in that does nothing if it can't
/// start, so a notification problem never stops the app opening.
Future<AppNotifications> _notifications(void Function() onOpenOutbox) async {
  try {
    final notifications =
        await LocalAppNotifications.create(onOpenOutbox: onOpenOutbox);
    if (await notifications.launchedFromNotification()) {
      onOpenOutbox();
    }
    return notifications;
  } catch (error) {
    debugPrint('Notifications unavailable: $error');
    return const NoNotifications();
  }
}
