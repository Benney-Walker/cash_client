import 'package:flutter/foundation.dart';

import '../auth/device_id.dart';
import '../collector/idempotency.dart';
import 'company_backend.dart';
import 'config_rejected.dart';
import 'config_signing_key.dart';
import 'config_verifier.dart';
import 'credit_union_config.dart';
import 'device_registration.dart';
import 'device_status.dart';
import 'identity_store.dart';
import 'kept_payments_note.dart';
import 'provisioning_api.dart';
import 'provisioning_failure.dart';
import 'provisioning_problem.dart';
import 'provisioning_stage.dart';
import 'setup_code_formatter.dart';
import 'status_check_result.dart';

/// Which credit union this phone belongs to (company backend doc, Part 3):
///
/// - at start, the stored signed config is checked; with a valid one the
///   app opens as that credit union's app (or its suspended screen, if it
///   was suspended), without one it shows setup;
/// - setup registers the phone, activates it with the setup code and keeps
///   the verified config;
/// - the status check (on the schedule in `StatusCheckSchedule`) says
///   whether the phone is still tied: released, the app signs out, keeps
///   any payments for that credit union and shows setup again; suspended,
///   it signs out and shows the suspended screen, keeping the config.
///   Unreachable, it carries on with the config it has;
/// - a `403 SERVICE_SUSPENDED` from the credit union's backend suspends at
///   once ([reportServiceSuspended]).
class ProvisioningController extends ChangeNotifier {
  ProvisioningController({
    required this._store,
    required this._deviceIds,
    required this._api,
    required this._verifier,
    this._developmentBackendUrl = '',
    this._isBuildConfigured = true,
    DateTime Function()? now,
    String Function()? newAppId,
  })  : _now = now ?? DateTime.now,
        _newAppId = newAppId ?? newIdempotencyKey;

  static const _phoneIdMessage =
      "Couldn't read this phone's ID, which setup needs. Restart the app "
      'and try again.';
  static const _storageMessage =
      "This phone's setup couldn't be read. Restart the app and try again.";
  static const _codeLengthMessage = 'Enter the 12-character setup code.';
  static const _notReadyMessage =
      "This build can't set up phones yet: it has no company server "
      'address or signing key. Contact Bynex Labs.';

  final IdentityStore _store;
  final DeviceIdSource _deviceIds;
  final ProvisioningApi _api;
  final ConfigVerifier _verifier;
  final String _developmentBackendUrl;
  final bool _isBuildConfigured;
  final DateTime Function() _now;
  final String Function() _newAppId;

  /// Runs when Bynex Labs released the phone, before the config goes:
  /// signs the collector out and returns how many payments are still on
  /// the phone for that credit union. Set by the app.
  Future<int> Function(CreditUnionConfig released)? onReleased;

  /// Runs when the credit union is suspended: signs the collector out and
  /// returns how many payments are waiting on the phone, or null when it
  /// can't tell (no app open). Set by the app.
  Future<int?> Function(CreditUnionConfig suspended)? onSuspended;

  ProvisioningStage _stage = ProvisioningStage.loading;
  CreditUnionConfig? _config;
  List<KeptPaymentsNote> _keptPayments = const [];
  String? _startError;
  String? _appId;
  String? _deviceId;
  DeviceRegistration? _registration;
  int _waitingWhileSuspended = 0;
  DateTime? _lastSuccessfulCheck;
  Future<bool>? _checking;
  bool _suspending = false;

  ProvisioningStage get stage => _stage;

  /// Set while [stage] is [ProvisioningStage.ready] or
  /// [ProvisioningStage.suspended].
  CreditUnionConfig? get config => _config;

  /// Payments waiting on the phone while suspended, for the suspended
  /// screen.
  int get waitingPayments => _waitingWhileSuspended;

  /// When the company backend last answered a status check.
  DateTime? get lastSuccessfulCheck => _lastSuccessfulCheck;

  /// Payments kept after earlier releases, for the setup screen.
  List<KeptPaymentsNote> get keptPayments => _keptPayments;

  /// Why setup can't go ahead (no phone ID, or a build without the company
  /// address or key); null when it can.
  String? get startError =>
      _isBuildConfigured ? _startError : _notReadyMessage;

  /// Whether this build was given the company backend's address and a
  /// valid public key (`COMPANY_BACKEND_URL`, `CONFIG_PUBLIC_KEY`).
  static bool get isShippedBuildConfigured =>
      CompanyBackend.isConfigured && ConfigSigningKey.isConfigured;

  /// Opens with the stored config if it passes every check, otherwise
  /// setup. Then checks with the company backend in the background.
  Future<void> start() async {
    try {
      await _start();
    } catch (error) {
      // Secure storage failing: say so on the setup screen rather than
      // never opening.
      debugPrint('Provisioning failed to start: $error');
      _startError = _storageMessage;
      _showSetup();
    }
  }

  Future<void> _start() async {
    if (_developmentBackendUrl.isNotEmpty) {
      _becomeReady(CreditUnionConfig.development(_developmentBackendUrl));
      return;
    }
    _keptPayments = await _store.readKeptPayments();
    // Without the key every stored config would look forged and be deleted.
    if (!_isBuildConfigured) {
      _showSetup();
      return;
    }
    final identity = await _loadIdentity();
    if (!identity) {
      _showSetup();
      return;
    }
    final stored = await _verifiedStoredConfig();
    if (stored == null) {
      _showSetup();
      return;
    }
    final waiting = await _store.readSuspendedWaiting();
    if (waiting == null) {
      _becomeReady(stored);
    } else {
      // Reopens on the suspended screen (owner decision, 5 December 2026).
      _waitingWhileSuspended = waiting;
      _becomeSuspended(stored);
    }
    // Never blocks the app (company backend doc, Part 3.4).
    checkStatus().catchError((Object error) {
      debugPrint('Status check failed: $error');
      return false;
    });
  }

  /// Sets the phone up with [setupCode]. Throws [ProvisioningFailure] with
  /// the message to show.
  Future<void> activate(String setupCode) async {
    final code = SetupCodeFormatter.normalize(setupCode);
    if (code.length != SetupCodeFormatter.codeLength) {
      throw const ProvisioningFailure(
        ProvisioningProblem.validation,
        detail: _codeLengthMessage,
      );
    }
    if (startError != null || _appId == null || _deviceId == null) {
      throw const ProvisioningFailure(ProvisioningProblem.unexpected);
    }
    final raw = await _activateWithRetry(code);
    final CreditUnionConfig config;
    try {
      config = await _verify(raw);
    } on ConfigRejected catch (rejection) {
      debugPrint('New config refused: $rejection');
      throw const ProvisioningFailure(ProvisioningProblem.unexpected);
    }
    await _store.saveConfig(raw);
    _registration = null;
    await _forgetKeptPayments(config.creditUnionId);
    _becomeReady(config);
  }

  /// Asks the company backend whether the phone is still tied (company
  /// backend doc, Part 3.4). One check at a time: a second call joins the
  /// running one. True when the company backend answered; problems
  /// reaching it are left for the next scheduled check.
  Future<bool> checkStatus() =>
      _checking ??= _checkStatus().whenComplete(() => _checking = null);

  /// "Try again" on the suspended screen. True when the company backend
  /// answered (whether or not access is back).
  Future<bool> tryAgain() async {
    final config = _config;
    if (config != null && config.isDevelopment) {
      // No company backend to ask: the credit union's backend decides.
      await _resume();
      return true;
    }
    return checkStatus();
  }

  /// The credit union's backend answered `403 SERVICE_SUSPENDED`: the
  /// instant path, which also works when the company backend can't be
  /// reached (company backend doc, Part 3.7).
  Future<void> reportServiceSuspended() async {
    final config = _config;
    if (config == null || _stage != ProvisioningStage.ready || _suspending) {
      return;
    }
    await _suspend(config);
  }

  Future<bool> _checkStatus() async {
    final config = _config;
    if (config == null || config.isDevelopment) {
      return false;
    }
    final StatusCheckResult result;
    try {
      result = await _api.status(config.raw);
    } on ProvisioningFailure catch (failure) {
      if (failure.problem == ProvisioningProblem.invalidConfig) {
        await _release(config);
        return true;
      }
      debugPrint('Status check skipped: $failure');
      return false;
    }
    _lastSuccessfulCheck = _now();
    switch (result.status) {
      case DeviceStatus.released:
        await _release(config);
        return true;
      case DeviceStatus.suspended:
        await _suspend(config);
        return true;
      case DeviceStatus.active:
        await _resume();
    }
    final updated = result.updatedConfig;
    if (updated != null) {
      await _adoptUpdatedConfig(updated);
    }
    return true;
  }

  Future<bool> _loadIdentity() async {
    var appId = await _store.readAppId();
    if (appId == null) {
      appId = _newAppId();
      await _store.saveAppId(appId);
    }
    _appId = appId;
    try {
      final deviceId = await _deviceIds.read();
      _deviceId = deviceId;
      // The background sync can't read it, so it checks against this copy.
      await _store.saveDeviceId(deviceId);
      return true;
    } on DeviceIdUnavailable {
      _startError = _phoneIdMessage;
      return false;
    }
  }

  Future<CreditUnionConfig?> _verifiedStoredConfig() async {
    final raw = await _store.readConfig();
    if (raw == null) {
      return null;
    }
    try {
      return await _verify(raw);
    } on ConfigRejected catch (rejection) {
      // Changed, copied from another phone or from an older install.
      debugPrint('Stored config refused: $rejection');
      await _store.deleteConfig();
      return null;
    }
  }

  Future<String> _activateWithRetry(String code) async {
    try {
      return await _activateOnce(code);
    } on ProvisioningFailure catch (failure) {
      switch (failure.problem) {
        case ProvisioningProblem.invalidToken:
          // Expired while the code was being typed: a new token, once.
          _registration = null;
          return _activateOnce(code);
        default:
          rethrow;
      }
    }
  }

  Future<String> _activateOnce(String code) async {
    final registration = await _currentRegistration();
    return _api.activate(
      registrationToken: registration.token,
      setupCode: code,
    );
  }

  /// The token from the last registration, or a new one. An expired token
  /// is refused at activation, which registers again ([_activateWithRetry]).
  Future<DeviceRegistration> _currentRegistration() async {
    final existing = _registration;
    if (existing != null) {
      return existing;
    }
    final String deviceName;
    try {
      deviceName = await _deviceIds.readName();
    } on DeviceIdUnavailable {
      throw const ProvisioningFailure(ProvisioningProblem.unexpected);
    }
    final fresh = await _api.register(
      appId: _appId!,
      deviceId: _deviceId!,
      deviceName: deviceName,
    );
    _registration = fresh;
    return fresh;
  }

  Future<void> _adoptUpdatedConfig(String raw) async {
    try {
      final config = await _verify(raw);
      await _store.saveConfig(raw);
      if (_stage == ProvisioningStage.suspended) {
        _becomeSuspended(config);
        return;
      }
      _becomeReady(config);
    } on ConfigRejected catch (rejection) {
      // Keep the one that works (API spec section 4).
      debugPrint('Updated config refused: $rejection');
    }
  }

  Future<void> _release(CreditUnionConfig config) async {
    var kept = await onReleased?.call(config) ?? 0;
    // Released while suspended: no app open to count, but the suspended
    // screen's count is still right (nothing could be sent meanwhile).
    if (kept == 0 && _stage == ProvisioningStage.suspended) {
      kept = _waitingWhileSuspended;
    }
    if (kept > 0) {
      await _rememberKeptPayments(
        KeptPaymentsNote(
          creditUnionId: config.creditUnionId,
          creditUnionName: config.creditUnionName,
          count: kept,
        ),
      );
    }
    await _store.deleteConfig();
    await _store.clearSuspended();
    _showSetup();
  }

  /// Signs out and shows the suspended screen; the config and app ID stay
  /// (company backend doc, Part 3.4).
  Future<void> _suspend(CreditUnionConfig config) async {
    if (_stage == ProvisioningStage.suspended) {
      return;
    }
    _suspending = true;
    try {
      final waiting = await onSuspended?.call(config);
      _waitingWhileSuspended =
          waiting ?? await _store.readSuspendedWaiting() ?? 0;
      await _store.saveSuspended(_waitingWhileSuspended);
      _becomeSuspended(config);
    } finally {
      _suspending = false;
    }
  }

  /// Access is back: the credit union's sign-in again.
  Future<void> _resume() async {
    final config = _config;
    if (_stage != ProvisioningStage.suspended || config == null) {
      return;
    }
    await _store.clearSuspended();
    _waitingWhileSuspended = 0;
    _becomeReady(config);
  }

  Future<void> _rememberKeptPayments(KeptPaymentsNote note) async {
    _keptPayments = [
      for (final existing in _keptPayments)
        if (existing.creditUnionId != note.creditUnionId) existing,
      note,
    ];
    await _store.saveKeptPayments(_keptPayments);
  }

  /// Set up for that credit union again: its payments are sent from now on.
  Future<void> _forgetKeptPayments(String creditUnionId) async {
    _keptPayments = [
      for (final existing in _keptPayments)
        if (existing.creditUnionId != creditUnionId) existing,
    ];
    await _store.saveKeptPayments(_keptPayments);
  }

  Future<CreditUnionConfig> _verify(String raw) =>
      _verifier.verify(raw, appId: _appId!, deviceId: _deviceId!);

  void _becomeReady(CreditUnionConfig config) {
    _config = config;
    _stage = ProvisioningStage.ready;
    notifyListeners();
  }

  void _becomeSuspended(CreditUnionConfig config) {
    _config = config;
    _stage = ProvisioningStage.suspended;
    notifyListeners();
  }

  void _showSetup() {
    _config = null;
    _stage = ProvisioningStage.setup;
    notifyListeners();
  }
}
