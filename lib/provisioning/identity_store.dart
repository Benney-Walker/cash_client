import 'kept_payments_note.dart';

/// Where the phone keeps its provisioning identity: the app ID, the
/// phone's ID (for the background sync, which can't read it), the signed
/// config and notes about payments kept after a release.
abstract interface class IdentityStore {
  Future<String?> readAppId();
  Future<void> saveAppId(String appId);

  Future<String?> readDeviceId();
  Future<void> saveDeviceId(String deviceId);

  /// The signed config exactly as received.
  Future<String?> readConfig();
  Future<void> saveConfig(String config);
  Future<void> deleteConfig();

  Future<List<KeptPaymentsNote>> readKeptPayments();
  Future<void> saveKeptPayments(List<KeptPaymentsNote> notes);
}
