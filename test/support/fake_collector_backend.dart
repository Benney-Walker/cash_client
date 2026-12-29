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

  /// Answers the members list with [members] and records payments, echoing
  /// the key it was sent. As the backend does since its PR #33, a new
  /// payment or submission answers 201 and a resend 200.
  ///
  /// For a manager (banking PR #44): `GET /branches` lists Tarkwa and
  /// Takoradi, `GET /staff/me` puts them in Tarkwa, and a members request
  /// with `branchId` answers [otherBranchMembers].
  static FakeCollectorBackend working({
    List<CollectorMember> members = const [amaOwusu, yawBoateng],
    List<CollectorMember> otherBranchMembers = const [yawBoateng],
  }) {
    final recordedKeys = <String>{};
    var submitted = false;
    return FakeCollectorBackend((request) {
      if (request.method == 'GET' &&
          request.url.path.endsWith('/collectors/me/members')) {
        final branchId = request.url.queryParameters['branchId'];
        return http.Response(
          membersBody(branchId == null || branchId == tarkwaBranch.id
              ? members
              : otherBranchMembers),
          200,
        );
      }
      if (request.method == 'GET' && request.url.path.endsWith('/branches')) {
        return http.Response(
          jsonEncode([
            {'id': takoradiBranch.id, 'name': takoradiBranch.name},
            {'id': tarkwaBranch.id, 'name': tarkwaBranch.name},
          ]),
          200,
        );
      }
      if (request.method == 'GET' && request.url.path.endsWith('/staff/me')) {
        return http.Response(
          jsonEncode({
            'staffId': 'STF010',
            'branchId': tarkwaBranch.id,
            'branchName': tarkwaBranch.name,
          }),
          200,
        );
      }
      if (request.method == 'POST' &&
          request.url.path.endsWith('/collectors/me/payments')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final key = body['idempotencyKey'] as String;
        return http.Response(
          paymentBody(idempotencyKey: key),
          recordedKeys.add(key) ? 201 : 200,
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
        if (request.method != 'POST') {
          return http.Response(submissionsPage(), 200);
        }
        final status = submitted ? 200 : 201;
        submitted = true;
        return http.Response(jsonEncode(submissionJson()), status);
      }
      return http.Response(errorBody(404, 'Not found'), 404);
    });
  }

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
