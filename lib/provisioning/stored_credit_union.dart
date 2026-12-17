import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import 'config_rejected.dart';
import 'config_verifier.dart';
import 'credit_union_config.dart';
import 'identity_store.dart';
import 'secure_identity_store.dart';

/// The verified config for the background sync, which runs without the app
/// and can't read the phone's ID itself: it checks against the copy the app
/// saved at its last start.
abstract final class StoredCreditUnion {
  /// Null when the phone isn't set up or the stored config fails a check;
  /// the open app deals with that, so nothing is deleted here.
  static Future<CreditUnionConfig?> load({
    IdentityStore? store,
    ConfigVerifier? verifier,
  }) async {
    if (AppConfig.apiBaseUrl.isNotEmpty) {
      return const CreditUnionConfig.development(AppConfig.apiBaseUrl);
    }
    final identity = store ?? SecureIdentityStore();
    final raw = await identity.readConfig();
    final appId = await identity.readAppId();
    final deviceId = await identity.readDeviceId();
    if (raw == null || appId == null || deviceId == null) {
      return null;
    }
    try {
      return await (verifier ?? ConfigVerifier.shipped())
          .verify(raw, appId: appId, deviceId: deviceId);
    } on ConfigRejected catch (rejection) {
      debugPrint('Background sync skipped: $rejection');
      return null;
    }
  }
}
