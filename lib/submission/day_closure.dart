import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../collector/collector_api.dart';
import '../collector/collector_models.dart';
import '../storage/app_database.dart';

part 'submitted_day.dart';
part 'submitted_day_store.dart';
part 'sqlite_submitted_day_store.dart';

/// Whether the signed-in collector has submitted today and is waiting for
/// approval (decision D35: submitting closes the day, so no more payments
/// until it's approved). Since banking PR #46 (30 Dec 2026) each day is
/// submitted on its own: a missed earlier day waiting doesn't close today.
///
/// The backend refuses payments after a submission, but the app keeps its
/// own note too, so that a payment taken offline after submitting isn't
/// saved on the phone only to be refused at the next sync. The note is
/// cleared when the session ends: approval signs the collector out.
class DayClosure extends ChangeNotifier {
  DayClosure({
    required this._store,
    required this._staffId,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final SubmittedDayStore _store;
  final String? Function() _staffId;
  final DateTime Function() _now;

  SubmittedDay? _day;

  /// True while the signed-in collector's submission of today waits for
  /// approval. A note from an earlier day (the phone was offline since)
  /// doesn't close today.
  bool get isClosed {
    final day = _day;
    return day != null && day.staffId == _staffId() && day.isFor(_now());
  }

  /// Reads the note kept on the phone.
  Future<void> load() async {
    try {
      _day = await _store.read();
    } catch (_) {
      _day = null;
    }
    notifyListeners();
  }

  /// Asks the backend for the collector's submission of today and updates
  /// the note. Leaves it alone when the backend can't be reached.
  Future<void> refresh(CollectorApi api) async {
    try {
      update(await api.fetchSubmissionFor(_now()));
    } catch (_) {
      // Offline: keep what the phone knows.
    }
  }

  /// Records what the backend said about today's submission. One for
  /// another day leaves today open.
  void update(DaySubmission? latest) {
    final staffId = _staffId();
    if (staffId == null) {
      return;
    }
    if (latest != null && latest.isWaiting && latest.isFor(_now())) {
      _set(SubmittedDay(
        staffId: staffId,
        submissionId: latest.id,
        collectionDate: latest.collectionDate,
      ));
    } else {
      _set(null);
    }
  }

  /// The session ended or the collector signed out.
  void clear() => _set(null);

  void _set(SubmittedDay? day) {
    if (day == _day) {
      return;
    }
    _day = day;
    notifyListeners();
    // Best effort; the backend still refuses payments after a submission.
    (day == null ? _store.clear() : _store.save(day))
        .catchError((Object _) {});
  }
}
