part of 'fakes.dart';

/// An [AuthApi] whose refresh endpoint answers with [refresh] each time it's
/// called. [calls] counts the refresh calls. [delay] holds each answer back,
/// so tests can make requests overlap.
class FakeRefreshApi {
  FakeRefreshApi(this.refresh, {this.delay = Duration.zero});

  /// Status and body to answer with. Change it between calls if needed.
  (int, String) refresh;
  final Duration delay;
  int calls = 0;

  /// When true, the refresh call fails as if the phone had no connection.
  bool offline = false;

  /// Refresh tokens the app sent, in order.
  final sentRefreshTokens = <String>[];

  /// Device IDs sent with each refresh (null when none was sent).
  final sentDeviceIds = <String?>[];

  /// Refresh tokens the app sent to `logout`.
  final loggedOut = <String>[];

  late final AuthApi api = AuthApi(
    baseUrl: testBaseUrl,
    client: MockClient((request) async {
      if (request.url.path.endsWith('/logout')) {
        loggedOut.add(
            (jsonDecode(request.body) as Map)['refreshToken'] as String);
        return http.Response('', 204);
      }
      if (request.url.path.endsWith('/refresh-collector-token')) {
        calls++;
        final body = jsonDecode(request.body) as Map;
        sentRefreshTokens.add(body['refreshToken'] as String);
        sentDeviceIds.add(body['deviceId'] as String?);
        if (delay > Duration.zero) {
          await Future<void>.delayed(delay);
        }
        if (offline) {
          throw http.ClientException('no connection');
        }
        final (status, reply) = refresh;
        return http.Response(reply, status);
      }
      return http.Response(loginBody(), 200);
    }),
  );

  /// Refresh tokens rotate: the backend sends a new access token and a new
  /// refresh token (15 Nov 2026).
  static (int, String) issues(
    String token, {
    String refreshToken = 'next-refresh-token',
  }) =>
      (200, jsonEncode({'authToken': token, 'refreshToken': refreshToken}));

  static (int, String) refuses() =>
      (401, errorBody(401, 'Invalid refresh token'));
}
