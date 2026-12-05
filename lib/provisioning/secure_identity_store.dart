import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'identity_store.dart';
import 'kept_payments_note.dart';

/// [IdentityStore] in Android's Keystore-backed secure storage, private to
/// the app, next to the sign-in session (owner decision, 4 December 2026).
/// Uninstalling the app removes it; setting up again with the same credit
/// union's code then gets a fresh config.
class SecureIdentityStore implements IdentityStore {
  SecureIdentityStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const _appIdKey = 'provisioning_app_id';
  static const _deviceIdKey = 'provisioning_device_id';
  static const _configKey = 'provisioning_config';
  static const _keptPaymentsKey = 'provisioning_kept_payments';
  static const _suspendedKey = 'provisioning_suspended_waiting';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readAppId() => _storage.read(key: _appIdKey);

  @override
  Future<void> saveAppId(String appId) =>
      _storage.write(key: _appIdKey, value: appId);

  @override
  Future<String?> readDeviceId() => _storage.read(key: _deviceIdKey);

  @override
  Future<void> saveDeviceId(String deviceId) =>
      _storage.write(key: _deviceIdKey, value: deviceId);

  @override
  Future<String?> readConfig() => _storage.read(key: _configKey);

  @override
  Future<void> saveConfig(String config) =>
      _storage.write(key: _configKey, value: config);

  @override
  Future<void> deleteConfig() => _storage.delete(key: _configKey);

  @override
  Future<List<KeptPaymentsNote>> readKeptPayments() async {
    final raw = await _storage.read(key: _keptPaymentsKey);
    if (raw == null) {
      return const [];
    }
    try {
      final json = jsonDecode(raw);
      if (json is! List) {
        return const [];
      }
      return [
        for (final entry in json)
          if (KeptPaymentsNote.fromJson(entry) case final note?) note,
      ];
    } on FormatException catch (error) {
      // Only the notice is lost; the payments themselves stay in their
      // credit union's database.
      debugPrint('Kept-payments notes unreadable: $error');
      return const [];
    }
  }

  @override
  Future<int?> readSuspendedWaiting() async {
    final value = await _storage.read(key: _suspendedKey);
    return value == null ? null : int.tryParse(value) ?? 0;
  }

  @override
  Future<void> saveSuspended(int waitingPayments) =>
      _storage.write(key: _suspendedKey, value: '$waitingPayments');

  @override
  Future<void> clearSuspended() => _storage.delete(key: _suspendedKey);

  @override
  Future<void> saveKeptPayments(List<KeptPaymentsNote> notes) {
    if (notes.isEmpty) {
      return _storage.delete(key: _keptPaymentsKey);
    }
    return _storage.write(
      key: _keptPaymentsKey,
      value: jsonEncode([for (final note in notes) note.toJson()]),
    );
  }
}
