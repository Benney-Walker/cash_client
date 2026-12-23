part of 'fakes.dart';

/// A scripted collector backend. [handler] answers each request; [requests]
/// collects what the app sent.
class FakeCollectorBackend {
  FakeCollectorBackend(this.handler);

  http.Response Function(http.Request request) handler;
  final requests = <http.Request>[];

  late final CollectorApi api = CollectorApi(
    baseUrl: testBaseUrl,
    client: MockClient((request) async {
      requests.add(request);
      return handler(request);
    }),
  );

  /// Answers the members list with [members] and records payments as
  /// PENDING, echoing the key it was sent.
  static FakeCollectorBackend working({
    List<CollectorMember> members = const [amaOwusu, yawBoateng],
  }) =>
      FakeCollectorBackend((request) {
        if (request.method == 'GET' &&
            request.url.path.endsWith('/collectors/me/members')) {
          return http.Response(membersBody(members), 200);
        }
        if (request.method == 'POST' &&
            request.url.path.endsWith('/collectors/me/payments')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            paymentBody(idempotencyKey: body['idempotencyKey'] as String),
            200,
          );
        }
        if (request.method == 'GET' &&
            request.url.path.endsWith('/collectors/me/payments')) {
          return http.Response(daySummaryBody(), 200);
        }
        if (request.method == 'POST' &&
            request.url.path.endsWith('/collectors/me/locations')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'stored': (body['points'] as List).length,
              'duplicates': 0,
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/collectors/me/submissions')) {
          return request.method == 'POST'
              ? http.Response(jsonEncode(submissionJson()), 200)
              : http.Response(submissionsPage(), 200);
        }
        return http.Response(errorBody(404, 'Not found'), 404);
      });

  /// Payments sent (`POST /api/v1/collectors/me/payments`).
  List<http.Request> get paymentRequests => [
        for (final r in requests)
          if (r.method == 'POST' &&
              r.url.path.endsWith('/collectors/me/payments'))
            r,
      ];

  /// Location batches sent (`POST /api/v1/collectors/me/locations`).
  List<http.Request> get locationRequests => [
        for (final r in requests)
          if (r.method == 'POST' &&
              r.url.path.endsWith('/collectors/me/locations'))
            r,
      ];

  /// Submissions sent (`POST /api/v1/collectors/me/submissions`).
  List<http.Request> get submitRequests => [
        for (final r in requests)
          if (r.method == 'POST' &&
              r.url.path.endsWith('/collectors/me/submissions'))
            r,
      ];
}
