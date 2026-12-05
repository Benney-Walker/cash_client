import 'kept_payments_note.dart';

/// Where the phone keeps its provisioning identity: the app ID, the
/// phone's ID (for the background sync, which can't read it), the signed
/// config, notes about payments kept after a release, and whether the
/// credit union is suspended.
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

  /// While the credit union is suspended: how many payments were waiting on
  /// the phone. Null when it isn't suspended. Kept so the app reopens on the
  /// suspended screen (owner decision, 5 December 2026).
  Future<int?> readSuspendedWaiting();
  Future<void> saveSuspended(int waitingPayments);
  Future<void> clearSuspended();
}
