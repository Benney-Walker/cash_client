import 'dart:convert';

part 'api_failure.dart';

class ApiException implements Exception {
  const ApiException(this.failure, {this.message, this.statusCode});

  static const _serviceSuspendedCode = 'SERVICE_SUSPENDED';

  final ApiFailure failure;

  /// The backend's own `message`, when it sent one.
  final String? message;
  final int? statusCode;

  /// Reads the backend's standard error body:
  /// `{timestamp, status, error, message, path}`, plus `errors` (a map of
  /// field to message) for validation failures.
  factory ApiException.fromResponse(int statusCode, String body) {
    final failure = switch (statusCode) {
      400 => ApiFailure.validation,
      401 => ApiFailure.unauthorized,
      403 when isServiceSuspended(body) => ApiFailure.serviceSuspended,
      403 => ApiFailure.forbidden,
      404 => ApiFailure.notFound,
      409 => ApiFailure.conflict,
      >= 500 => ApiFailure.server,
      _ => ApiFailure.unexpectedResponse,
    };
    return ApiException(
      failure,
      message: _messageFrom(body),
      statusCode: statusCode,
    );
  }

  /// Whether an error body is the credit union backend's
  /// `SERVICE_SUSPENDED` (company backend doc, Part 3.7).
  static bool isServiceSuspended(String body) {
    try {
      final json = jsonDecode(body);
      return json is Map<String, dynamic> &&
          json['code'] == _serviceSuspendedCode;
    } on FormatException {
      return false;
    }
  }

  static String? _messageFrom(String body) {
    try {
      final json = jsonDecode(body);
      if (json is! Map<String, dynamic>) {
        return null;
      }
      // Field errors are more useful than the generic "Validation failed".
      final errors = json['errors'];
      if (errors is Map && errors.isNotEmpty) {
        return errors.values.whereType<String>().join('\n');
      }
      final message = json['message'];
      return message is String && message.isNotEmpty ? message : null;
    } on FormatException {
      return null;
    }
  }

  @override
  String toString() =>
      'ApiException($failure, status: $statusCode, message: $message)';
}
