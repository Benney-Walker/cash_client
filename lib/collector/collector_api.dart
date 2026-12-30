import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api/api_exception.dart';
import '../api/endpoint.dart';
import '../common/money.dart';
import '../location/location_point.dart';
import 'collector_models.dart';

/// Calls the backend's collector endpoints (`/api/v1/collectors/me/**`,
/// open to collectors, agents and managers since banking PR #44), plus the
/// branch list and own profile a manager's branch choice needs. [client] should be the app's `AuthenticatedClient`, which adds the
/// token and refreshes it when it expires.
class CollectorApi {
  static const _firstSuccessStatus = 200;
  static const _firstRedirectStatus = 300;

  CollectorApi({
    required this._baseUrl,
    required this._client,
    this.timeout = const Duration(seconds: 20),
  });

  final String _baseUrl;
  final http.Client _client;
  final Duration timeout;

  /// `GET /api/v1/collectors/me/members`: active members in the signed-in
  /// person's branch with their savings and shares accounts, or, for a
  /// manager, in [branchId]'s.
  Future<List<CollectorMember>> fetchMembers({String? branchId}) async {
    final response = await _send(
      () => _client.get(
        apiUri(
          _baseUrl,
          '/api/v1/collectors/me/members',
          branchId == null ? null : {'branchId': branchId},
        ),
        headers: const {'Accept': 'application/json'},
      ),
    );
    final json = _decode(response.body);
    if (json is! List) {
      throw _unexpected();
    }
    final members = <CollectorMember>[];
    for (final entry in json) {
      final member = CollectorMember.fromJson(entry);
      if (member == null) {
        throw _unexpected();
      }
      members.add(member);
    }
    return members;
  }

  /// `GET /api/v1/branches`: every branch, for a manager's branch choice.
  Future<List<Branch>> fetchBranches() async {
    final response = await _send(
      () => _client.get(
        apiUri(_baseUrl, '/api/v1/branches'),
        headers: const {'Accept': 'application/json'},
      ),
    );
    final json = _decode(response.body);
    if (json is! List) {
      throw _unexpected();
    }
    final branches = <Branch>[];
    for (final entry in json) {
      final branch = Branch.fromJson(entry);
      if (branch == null) {
        throw _unexpected();
      }
      branches.add(branch);
    }
    return branches;
  }

  /// The signed-in manager's or agent's own branch, from `GET
  /// /api/v1/staff/me` (`branchId`, `branchName`); null when they have none.
  Future<Branch?> fetchOwnBranch() async {
    final response = await _send(
      () => _client.get(
        apiUri(_baseUrl, '/api/v1/staff/me'),
        headers: const {'Accept': 'application/json'},
      ),
    );
    final json = _decode(response.body);
    if (json is! Map<String, dynamic>) {
      throw _unexpected();
    }
    if (json['branchId'] == null) {
      return null;
    }
    final branch = Branch.fromJson({
      'id': json['branchId'],
      'name': json['branchName'] ?? '',
    });
    if (branch == null) {
      throw _unexpected();
    }
    return branch;
  }

  /// `POST /api/v1/collectors/me/payments`. Applied as soon as it arrives
  /// (COMPLETED or FAILED).
  ///
  /// Send the same [idempotencyKey] again to retry after a failure: if the
  /// first request did reach the backend, it returns that payment instead
  /// of recording a second one.
  ///
  /// [createdAt] is when the collector recorded it on the phone and
  /// [updatedAt] its last correction there (the same if never corrected).
  /// The backend applies the payment as soon as it arrives (backend,
  /// 23 Nov 2026): the app sends it only after its minute on the phone.
  /// It's refused (409) unless a location point taken within 15 minutes of
  /// [createdAt] reached the backend first, so [sendLocations] goes first.
  Future<CollectorPayment> recordPayment({
    required String idempotencyKey,
    required PaymentType type,
    required String accountNumber,
    required Cedis amount,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? description,
  }) async {
    final note = description?.trim();
    // The amount is written as a JSON number literal from its exact decimal
    // text. jsonEncode would go through a double, which can't hold every
    // pesewa amount exactly.
    final body = '{'
        '"idempotencyKey":${jsonEncode(idempotencyKey)},'
        '"type":${jsonEncode(type.wireName)},'
        '"accountNumber":${jsonEncode(accountNumber)},'
        '"amount":${amount.toDecimalString()}'
        '${note == null || note.isEmpty ? '' : ',"description":${jsonEncode(note)}'}'
        ',"createdAt":${jsonEncode(backendLocalTime(createdAt))}'
        ',"updatedAt":${jsonEncode(backendLocalTime(updatedAt))}'
        '}';
    final response = await _send(
      () => _client.post(
        apiUri(_baseUrl, '/api/v1/collectors/me/payments'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      ),
    );
    final payment = CollectorPayment.fromJson(_decode(response.body));
    if (payment == null) {
      throw _unexpected();
    }
    return payment;
  }

  /// `GET /api/v1/collectors/me/payments`: a day's payments with totals, today
  /// unless [day] is given (its date, in Accra time, which is UTC).
  Future<CollectorDaySummary> fetchDaySummary({DateTime? day}) async {
    final response = await _send(
      () => _client.get(
        apiUri(
          _baseUrl,
          '/api/v1/collectors/me/payments',
          day == null ? null : {'date': backendDate(day)},
        ),
        headers: const {'Accept': 'application/json'},
      ),
    );
    return CollectorDaySummary.fromJson(_decode(response.body)) ??
        (throw _unexpected());
  }

  /// `POST /api/v1/collectors/me/submissions`: closes the day (decision D35).
  ///
  /// Covers every payment not yet handed in; no more payments can be
  /// recorded until it's approved. The app sends every payment on the phone
  /// first (backend, 23 Nov 2026). Sending it again while waiting returns the same submission, so a retry
  /// after a lost response is safe.
  Future<DaySubmission> submitDay() async {
    final response = await _send(
      () => _client.post(
        apiUri(_baseUrl, '/api/v1/collectors/me/submissions'),
        headers: const {'Accept': 'application/json'},
      ),
    );
    return DaySubmission.fromJson(_decode(response.body)) ??
        (throw _unexpected());
  }

  /// `POST /api/v1/collectors/me/locations`: up to 500 location points (owner
  /// decisions 2026-11-23, D34). A point sent again is stored once, so a
  /// retry after a lost response is safe.
  Future<LocationBatchResult> sendLocations(List<LocationPoint> points) async {
    assert(points.isNotEmpty && points.length <= 500);
    final body = jsonEncode({
      'points': [
        for (final point in points)
          {
            'latitude': point.latitude,
            'longitude': point.longitude,
            'accuracyMeters': point.accuracyMeters,
            if (point.batteryPercent != null)
              'batteryPercent': point.batteryPercent,
            'trigger': point.trigger.wireName,
            if (point.paymentKey != null)
              'paymentIdempotencyKey': point.paymentKey,
            'recordedAt': backendLocalTime(point.recordedAt),
          },
      ],
    });
    final response = await _send(
      () => _client.post(
        apiUri(_baseUrl, '/api/v1/collectors/me/locations'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      ),
    );
    final json = _decode(response.body);
    final stored = json is Map<String, dynamic> ? json['stored'] : null;
    final duplicates = json is Map<String, dynamic> ? json['duplicates'] : null;
    if (stored is! int || duplicates is! int) {
      throw _unexpected();
    }
    return LocationBatchResult(stored: stored, duplicates: duplicates);
  }

  /// `GET /api/v1/collectors/me/submissions?page=0&size=[size]`: the
  /// collector's latest submissions, newest first.
  Future<List<DaySubmission>> fetchSubmissions({int size = 10}) async {
    final response = await _send(
      () => _client.get(
        apiUri(
          _baseUrl,
          '/api/v1/collectors/me/submissions',
          {'page': '0', 'size': '$size'},
        ),
        headers: const {'Accept': 'application/json'},
      ),
    );
    final json = _decode(response.body);
    final content = json is Map<String, dynamic> ? json['content'] : null;
    if (content is! List) {
      throw _unexpected();
    }
    return [
      for (final entry in content)
        DaySubmission.fromJson(entry) ?? (throw _unexpected()),
    ];
  }

  /// How many of the latest submissions are looked through for [today]'s:
  /// a missed day submitted after today's comes first.
  static const _latestToSearch = 5;

  /// `GET /api/v1/collectors/me/submissions?page=0&size=5`: the collector's
  /// submission for [today], or null if there's none. From a backend
  /// without `collectionDate`, the latest submission, as before.
  Future<DaySubmission?> fetchSubmissionFor(DateTime today) async {
    final response = await _send(
      () => _client.get(
        apiUri(
          _baseUrl,
          '/api/v1/collectors/me/submissions',
          const {'page': '0', 'size': '$_latestToSearch'},
        ),
        headers: const {'Accept': 'application/json'},
      ),
    );
    final json = _decode(response.body);
    final content = json is Map<String, dynamic> ? json['content'] : null;
    if (content is! List) {
      throw _unexpected();
    }
    for (final entry in content) {
      final submission = DaySubmission.fromJson(entry) ?? (throw _unexpected());
      if (submission.isFor(today)) {
        return submission;
      }
    }
    return null;
  }

  /// Runs a request and turns transport problems and answers outside 2xx
  /// into [ApiException]s. `AuthenticatedClient` throws its own
  /// [ApiException] when the session has ended; that passes straight
  /// through.
  ///
  /// Any 2xx is success: a new payment or submission answers 201 and a
  /// resend 200 (backend PR #33, "Create and Change Answers", 24 Dec 2026).
  Future<http.Response> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw const ApiException(ApiFailure.network);
    } on http.ClientException {
      throw const ApiException(ApiFailure.network);
    }
    if (!_isSuccess(response.statusCode)) {
      throw ApiException.fromResponse(response.statusCode, response.body);
    }
    return response;
  }

  static bool _isSuccess(int statusCode) =>
      statusCode >= _firstSuccessStatus && statusCode < _firstRedirectStatus;

  static Object? _decode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  static ApiException _unexpected() =>
      const ApiException(ApiFailure.unexpectedResponse, statusCode: 200);
}

/// [time] as the backend's `LocalDateTime` text, such as
/// `2026-11-15T10:00:00`.
///
/// The backend's clock runs on Africa/Accra time, which is UTC all year
/// (Ghana has no daylight saving), so the UTC wall time is exact whatever
/// time zone the phone is set to.
String backendLocalTime(DateTime time) {
  final t = time.toUtc();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year.toString().padLeft(4, '0')}-${two(t.month)}-${two(t.day)}'
      'T${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
}

/// [day]'s date as the backend's `LocalDate` text, such as `2026-11-15`,
/// in Accra time (UTC).
String backendDate(DateTime day) {
  final t = day.toUtc();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year.toString().padLeft(4, '0')}-${two(t.month)}-${two(t.day)}';
}

/// True when the backend looked at a payment and turned it down, as opposed
/// to the request not getting through (no connection, a timeout, a server
/// fault, an ended session). Sending it again unchanged would get the same
/// answer until someone at the office fixes the cause.
bool isRefusal(Object error) {
  if (error is! ApiException) {
    return false;
  }
  return switch (error.failure) {
    ApiFailure.validation ||
    ApiFailure.forbidden ||
    ApiFailure.notFound ||
    ApiFailure.conflict =>
      true,
    ApiFailure.unexpectedResponse =>
      (error.statusCode ?? 0) >= 400 && (error.statusCode ?? 0) < 500,
    _ => false,
  };
}

const _suspendedMessage =
    "This credit union's access is suspended. Contact Bynex Labs.";

/// What to tell the collector when a collector request fails. The backend's
/// own messages for refused payments are written for people ("This
/// member's first deposit must be made at the office"), so they're shown
/// as they are.
String collectorErrorMessage(Object error, {required String networkMessage}) {
  if (error is ApiException) {
    return switch (error.failure) {
      ApiFailure.network => networkMessage,
      ApiFailure.validation ||
      ApiFailure.forbidden ||
      ApiFailure.notFound ||
      ApiFailure.conflict =>
        error.message ?? "The server didn't accept this. Check and try again.",
      ApiFailure.unauthorized =>
        'Your session has ended. Sign in again to continue.',
      ApiFailure.serviceSuspended => _suspendedMessage,
      ApiFailure.server =>
        'The server had a problem. Try again in a few minutes.',
      ApiFailure.notConfigured =>
        'This build has no server address. It needs to be rebuilt with API_BASE_URL.',
      ApiFailure.unexpectedResponse =>
        "The server sent a response the app didn't understand. Try again.",
    };
  }
  return 'Something went wrong. Try again.';
}
