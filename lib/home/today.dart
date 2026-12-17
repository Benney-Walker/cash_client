import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../api/api_exception.dart';
import '../collector/collector_api.dart';
import '../collector/collector_models.dart';
import '../common/money.dart';
import '../outbox/outbox.dart';
import '../outbox/outbox_store.dart';
import '../storage/app_database.dart';
import '../sync/payment_sync.dart';

part 'today_view.dart';
part 'today_problem.dart';
part 'recent_state.dart';
part 'recent_payment.dart';
part 'saved_day_summary.dart';
part 'day_summary_store.dart';
part 'sqlite_day_summary_store.dart';

/// Home's live figures (Step 1, design T1, owner decisions 2026-11-24):
/// today's total, savings and shares, the number of payments, and the 5
/// latest payments.
///
/// - The server's day summary (`GET /api/collector/v1/payments`) plus the
///   payments still on the phone: the cash is already collected, and it's
///   what Submit hands in. Refused payments are left out of the figures
///   (the server didn't take them) but show in the list.
/// - Offline, the last summary downloaded today is used, saved on the
///   phone, with when it was downloaded.
/// - FAILED payments count in the number but not the money, as on the
///   server.
class TodayController extends ChangeNotifier {
  TodayController({
    required CollectorApi api,
    required Outbox outbox,
    required DaySummaryStore store,
    required String? Function() staffId,
    DateTime Function()? now,
  })  : _api = api,
        _outbox = outbox,
        _store = store,
        _staffId = staffId,
        _now = now ?? DateTime.now {
    _outbox.addListener(notifyListeners);
  }

  final CollectorApi _api;
  final Outbox _outbox;
  final DaySummaryStore _store;
  final String? Function() _staffId;
  final DateTime Function() _now;

  /// How many payments home lists before See all (owner decision).
  static const recentCount = 5;

  SavedDaySummary? _saved;
  TodayProblem _problem = TodayProblem.none;
  bool _refreshing = false;
  Future<void>? _running;

  bool get isRefreshing => _refreshing;

  /// Asks the server for today's summary and keeps it on the phone. Offline,
  /// falls back to the one saved today. Joins a refresh already running.
  Future<void> refresh() => _running ??= _refresh().whenComplete(() {
        _running = null;
      });

  Future<void> _refresh() async {
    final staffId = _staffId();
    if (staffId == null) {
      return;
    }
    _refreshing = true;
    notifyListeners();
    try {
      final summary = await _api.fetchDaySummary();
      if (_staffId() != staffId) {
        return;
      }
      _saved = SavedDaySummary(
        staffId: staffId,
        fetchedAt: _now().toUtc(),
        summary: summary,
      );
      _problem = TodayProblem.none;
      try {
        await _store.save(_saved!);
      } catch (_) {
        // Only the offline fallback is lost.
      }
    } catch (error) {
      _problem = error is ApiException && error.failure == ApiFailure.network
          ? TodayProblem.offline
          : TodayProblem.failed;
      if (_saved == null) {
        try {
          _saved = await _store.read();
        } catch (_) {
          _saved = null;
        }
      }
    } finally {
      _refreshing = false;
      notifyListeners();
    }
  }

  /// A sync finished. Payments that reached the server change its totals;
  /// a sync that got through after a failed download is a chance to try
  /// again.
  void synced(SyncReport report) {
    if (report.sent > 0 || (_problem != TodayProblem.none && !report.offline)) {
      refresh();
    }
  }

  /// The collector signed out or the session ended: nothing of theirs stays
  /// on screen, and the saved summary goes.
  void clear() {
    _saved = null;
    _problem = TodayProblem.none;
    notifyListeners();
    _store.clear().catchError((Object _) {});
  }

  /// What home shows now.
  TodayView get view {
    final now = _now().toUtc();
    final staffId = _staffId();
    final saved = _saved;
    final server = saved != null &&
            saved.staffId == staffId &&
            _sameDay(saved.fetchedAt, now)
        ? saved.summary
        : null;

    final onServer = {
      for (final p in server?.payments ?? const <CollectorPayment>[])
        p.idempotencyKey,
    };
    // Today's payments still on the phone that the server doesn't list yet.
    final onPhone = [
      for (final p in _outbox.items)
        if (_sameDay(p.createdAt, now) && !onServer.contains(p.idempotencyKey))
          p,
    ];
    final counted = [
      for (final p in onPhone)
        if (!p.isRefused) p,
    ];

    var savings = server?.savingsTotal.pesewas ?? 0;
    var shares = server?.sharesTotal.pesewas ?? 0;
    for (final p in counted) {
      if (p.type == PaymentType.shares) {
        shares += p.amount.pesewas;
      } else {
        savings += p.amount.pesewas;
      }
    }

    final recent = <RecentPayment>[
      for (final p in onPhone) RecentPayment.onPhone(p),
      for (final p in server?.payments ?? const <CollectorPayment>[])
        RecentPayment.fromServer(p),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return TodayView(
      savings: Cedis.pesewas(savings),
      shares: Cedis.pesewas(shares),
      count: (server?.count ?? 0) + counted.length,
      onPhone: counted.length,
      hasServerFigures: server != null,
      updatedAt: server == null ? null : saved!.fetchedAt,
      problem: _problem,
      recent: List.unmodifiable(recent.take(recentCount)),
    );
  }

  /// The backend's day is Africa/Accra, which is UTC.
  static bool _sameDay(DateTime a, DateTime b) {
    final x = a.toUtc();
    final y = b.toUtc();
    return x.year == y.year && x.month == y.month && x.day == y.day;
  }

  @override
  void dispose() {
    _outbox.removeListener(notifyListeners);
    super.dispose();
  }
}
