import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// Watches every answer from the credit union's backend for `403
/// SERVICE_SUSPENDED` (company backend doc, Part 3.7) and reports it, so
/// the app can sign out and show the suspended screen at once, whichever
/// call met it. The answer itself passes through unchanged.
class SuspensionAwareClient extends http.BaseClient {
  SuspensionAwareClient(this._inner, {required this.onSuspended});

  final http.Client _inner;

  /// Called each time an answer says the service is suspended.
  final void Function() onSuspended;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _inner.send(request);
    if (response.statusCode != HttpStatus.forbidden) {
      return response;
    }
    // Only a 403's body is read here; it's small, and it's handed on as is.
    final bytes = await response.stream.toBytes();
    if (ApiException.isServiceSuspended(utf8.decode(bytes, allowMalformed: true))) {
      onSuspended();
    }
    return http.StreamedResponse(
      http.ByteStream.fromBytes(bytes),
      response.statusCode,
      contentLength: bytes.length,
      request: response.request,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  @override
  void close() => _inner.close();
}
