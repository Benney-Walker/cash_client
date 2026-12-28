import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'company_backend.dart';
import 'device_registration.dart';
import 'device_status.dart';
import 'provisioning_failure.dart';
import 'provisioning_problem.dart';
import 'status_check_result.dart';

/// The company backend's device endpoints (company backend session log,
/// Part C.1 for the bodies and Part D.4 for the paths). Called before anyone
/// signs in, so no `Authorization` header.
class ProvisioningApi {
  ProvisioningApi({
    this._baseUrl = CompanyBackend.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  /// The spec suggests 15 seconds to read an answer.
  static const requestTimeout = Duration(seconds: 15);

  static const _registerPath = '/device-registrations';
  static const _activatePath = '/device-activations';
  static const _statusPath = '/device-status-checks';
  static const _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // The company backend's error codes for the apps. An answer without one
  // falls back to its HTTP status, per endpoint (the maps below).
  static const _codeProblems = {
    'INVALID_SETUP_CODE': ProvisioningProblem.invalidSetupCode,
    'INVALID_REGISTRATION_TOKEN': ProvisioningProblem.invalidToken,
    'CREDIT_UNION_INACTIVE': ProvisioningProblem.creditUnionInactive,
    'DEVICE_ALREADY_TIED': ProvisioningProblem.deviceAlreadyTied,
    'INVALID_CONFIG': ProvisioningProblem.invalidConfig,
  };
  static const _activateProblems = {
    HttpStatus.badRequest: ProvisioningProblem.invalidSetupCode,
    HttpStatus.unauthorized: ProvisioningProblem.invalidToken,
    HttpStatus.forbidden: ProvisioningProblem.creditUnionInactive,
    HttpStatus.conflict: ProvisioningProblem.deviceAlreadyTied,
  };
  static const _statusProblems = {
    HttpStatus.unauthorized: ProvisioningProblem.invalidConfig,
  };
  static const _registerProblems = <int, ProvisioningProblem>{};

  final String _baseUrl;
  final http.Client _client;

  /// `POST /device-registrations`: a token for the setup code to go with,
  /// valid about 10 minutes. The company backend refuses an expired one with
  /// a 401, and the caller registers again.
  Future<DeviceRegistration> register({
    required String appId,
    required String deviceId,
    required String deviceName,
  }) async {
    final json = await _post(
      _registerPath,
      {
        'appId': appId,
        'deviceId': deviceId,
        'deviceName': deviceName,
        'platform': CompanyBackend.platform,
      },
      _registerProblems,
    );
    final token = json['registrationToken'];
    if (token is! String || token.isEmpty) {
      throw const ProvisioningFailure(ProvisioningProblem.unexpected);
    }
    return DeviceRegistration(token: token);
  }

  /// `POST /device-activations`: the signed config, still to be verified.
  Future<String> activate({
    required String registrationToken,
    required String setupCode,
  }) async {
    final json = await _post(
      _activatePath,
      {'registrationToken': registrationToken, 'setupCode': setupCode},
      _activateProblems,
    );
    final config = json['config'];
    if (config is! String || config.isEmpty) {
      throw const ProvisioningFailure(ProvisioningProblem.unexpected);
    }
    return config;
  }

  /// `POST /device-status-checks` with the stored config.
  Future<StatusCheckResult> status(String config) async {
    final json = await _post(
      _statusPath,
      {'config': config},
      _statusProblems,
    );
    final status = switch (json['status']) {
      'ACTIVE' => DeviceStatus.active,
      'RELEASED' => DeviceStatus.released,
      'SUSPENDED' => DeviceStatus.suspended,
      _ => throw const ProvisioningFailure(ProvisioningProblem.unexpected),
    };
    final updated = json['updatedConfig'];
    return StatusCheckResult(
      status: status,
      updatedConfig: updated is String && updated.isNotEmpty ? updated : null,
    );
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, Object> body,
    Map<int, ProvisioningProblem> problems,
  ) async {
    final uri = Uri.parse('$_baseUrl${CompanyBackend.apiPath}$path');
    final http.Response response;
    try {
      response = await _client
          .post(uri, headers: _headers, body: jsonEncode(body))
          .timeout(requestTimeout);
    } on TimeoutException {
      throw const ProvisioningFailure(ProvisioningProblem.unreachable);
    } on SocketException {
      throw const ProvisioningFailure(ProvisioningProblem.unreachable);
    } on http.ClientException {
      throw const ProvisioningFailure(ProvisioningProblem.unreachable);
    }
    if (response.statusCode != HttpStatus.ok) {
      throw _failureFrom(response, problems);
    }
    final json = _decode(response.body);
    if (json == null) {
      throw const ProvisioningFailure(ProvisioningProblem.unexpected);
    }
    return json;
  }

  /// What an error answer means: its `code` when it has one, otherwise its
  /// status for the endpoint whose statuses are [problems].
  static ProvisioningFailure _failureFrom(
    http.Response response,
    Map<int, ProvisioningProblem> problems,
  ) {
    final status = response.statusCode;
    if (status >= HttpStatus.internalServerError) {
      return const ProvisioningFailure(ProvisioningProblem.unreachable);
    }
    final json = _decode(response.body);
    final detail = _fieldMessage(json);
    // A field that failed validation (no code): its own message says what's
    // wrong.
    if (status == HttpStatus.badRequest && detail != null) {
      return ProvisioningFailure(ProvisioningProblem.validation, detail: detail);
    }
    final code = json?['code'];
    if (code is String) {
      return ProvisioningFailure(
        _codeProblems[code] ?? ProvisioningProblem.unexpected,
      );
    }
    final problem = problems[status] ??
        (status == HttpStatus.badRequest
            ? ProvisioningProblem.validation
            : ProvisioningProblem.unexpected);
    return ProvisioningFailure(problem);
  }

  /// The first field message of a validation error, whose `message` is an
  /// object of field names to messages.
  static String? _fieldMessage(Map<String, dynamic>? json) {
    final message = json?['message'];
    if (message is! Map) {
      return null;
    }
    for (final value in message.values) {
      if (value is String && value.isNotEmpty) {
        return value;
      }
    }
    return null;
  }

  static Map<String, dynamic>? _decode(String body) {
    try {
      final json = jsonDecode(body);
      return json is Map<String, dynamic> ? json : null;
    } on FormatException {
      return null;
    }
  }
}
