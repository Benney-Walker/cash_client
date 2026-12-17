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

/// The company backend's provisioning endpoints (API spec sections 2–4).
/// Called before anyone signs in, so no `Authorization` header.
class ProvisioningApi {
  ProvisioningApi({
    String baseUrl = CompanyBackend.baseUrl,
    http.Client? client,
    DateTime Function()? now,
  })  : _baseUrl = baseUrl,
        _client = client ?? http.Client(),
        _now = now ?? DateTime.now;

  /// The spec suggests 15 seconds to read an answer.
  static const requestTimeout = Duration(seconds: 15);

  static const _registerPath = '/devices/register';
  static const _activatePath = '/devices/activate';
  static const _statusPath = '/devices/status';
  static const _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  final String _baseUrl;
  final http.Client _client;
  final DateTime Function() _now;

  /// `POST devices/register`: a token for the setup code to go with.
  Future<DeviceRegistration> register({
    required String appId,
    required String deviceId,
  }) async {
    final json = await _post(_registerPath, {
      'appId': appId,
      'deviceId': deviceId,
      'platform': CompanyBackend.platform,
    });
    final token = json['registrationToken'];
    final expiresIn = json['expiresInSeconds'];
    if (token is! String || token.isEmpty || expiresIn is! int) {
      throw const ProvisioningFailure(ProvisioningProblem.unexpected);
    }
    return DeviceRegistration(
      token: token,
      expiresAt: _now().add(Duration(seconds: expiresIn)),
    );
  }

  /// `POST devices/activate`: the signed config, still to be verified.
  Future<String> activate({
    required String registrationToken,
    required String setupCode,
  }) async {
    final json = await _post(_activatePath, {
      'registrationToken': registrationToken,
      'setupCode': setupCode,
    });
    final config = json['config'];
    if (config is! String || config.isEmpty) {
      throw const ProvisioningFailure(ProvisioningProblem.unexpected);
    }
    return config;
  }

  /// `POST devices/status` with the stored config.
  Future<StatusCheckResult> status(String config) async {
    final json = await _post(_statusPath, {'config': config});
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
  ) async {
    final uri = Uri.parse('$_baseUrl${CompanyBackend.provisioningPath}$path');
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
      throw _failureFrom(response);
    }
    final json = _decode(response.body);
    if (json == null) {
      throw const ProvisioningFailure(ProvisioningProblem.unexpected);
    }
    return json;
  }

  /// Branches on the error body's `code` (API spec section 7).
  static ProvisioningFailure _failureFrom(http.Response response) {
    final status = response.statusCode;
    if (status >= HttpStatus.internalServerError) {
      return const ProvisioningFailure(ProvisioningProblem.unreachable);
    }
    final json = _decode(response.body);
    final problem = switch (json?['code']) {
      'INVALID_SETUP_CODE' => ProvisioningProblem.invalidSetupCode,
      'INVALID_TOKEN' => ProvisioningProblem.invalidToken,
      'CREDIT_UNION_INACTIVE' => ProvisioningProblem.creditUnionInactive,
      'DEVICE_ALREADY_TIED' => ProvisioningProblem.deviceAlreadyTied,
      'INVALID_CONFIG' => ProvisioningProblem.invalidConfig,
      _ => switch (status) {
          HttpStatus.badRequest => ProvisioningProblem.validation,
          HttpStatus.conflict => ProvisioningProblem.conflict,
          _ => ProvisioningProblem.unexpected,
        },
    };
    return ProvisioningFailure(problem, detail: _fieldMessage(json));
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
