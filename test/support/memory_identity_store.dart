import 'package:cash_client/provisioning/identity_store.dart';
import 'package:cash_client/provisioning/kept_payments_note.dart';

/// In-memory [IdentityStore] for tests.
class MemoryIdentityStore implements IdentityStore {
  MemoryIdentityStore({this.appId, this.deviceId, this.config});

  String? appId;
  String? deviceId;
  String? config;
  List<KeptPaymentsNote> kept = const [];

  /// Payments waiting while suspended; null when not suspended.
  int? suspendedWaiting;

  @override
  Future<String?> readAppId() async => appId;

  @override
  Future<void> saveAppId(String appId) async {
    this.appId = appId;
  }

  @override
  Future<String?> readDeviceId() async => deviceId;

  @override
  Future<void> saveDeviceId(String deviceId) async {
    this.deviceId = deviceId;
  }

  @override
  Future<String?> readConfig() async => config;

  @override
  Future<void> saveConfig(String config) async {
    this.config = config;
  }

  @override
  Future<void> deleteConfig() async {
    config = null;
  }

  @override
  Future<int?> readSuspendedWaiting() async => suspendedWaiting;

  @override
  Future<void> saveSuspended(int waitingPayments) async {
    suspendedWaiting = waitingPayments;
  }

  @override
  Future<void> clearSuspended() async {
    suspendedWaiting = null;
  }

  @override
  Future<List<KeptPaymentsNote>> readKeptPayments() async => kept;

  @override
  Future<void> saveKeptPayments(List<KeptPaymentsNote> notes) async {
    kept = notes;
  }
}
