import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../collector/collector_api.dart';
import '../collector/collector_models.dart';
import '../storage/app_database.dart';

part 'submitted_day.dart';
part 'submitted_day_store.dart';
part 'sqlite_submitted_day_store.dart';

/// Whether the signed-in collector has submitted their day and is waiting
/// for approval (decision D35: submitting closes the day, so no more
/// payments until it's approved).
///
/// The backend refuses payments after a submission, but the app keeps its
/// own note too, so that a payment taken offline after submitting isn't
/// saved on the phone only to be refused at the next sync. The note is
/// cleared when the session ends: approval signs the collector out.
class DayClosure extends ChangeNotifier {
  DayClosure({
    required SubmittedDayStore store,
    required String? Function() staffId,
  })  : _store = store,
        _staffId = staffId;

  final SubmittedDayStore _store;
  final String? Function() _staffId;

  SubmittedDay? _day;

  /// True while the signed-in collector's submission waits for approval.
  bool get isClosed {
    final day = _day;
    return day != null && day.staffId == _staffId();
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

  /// Asks the backend for the collector's latest submission and updates
  /// the note. Leaves it alone when the backend can't be reached.
  Future<void> refresh(CollectorApi api) async {
    try {
      update(await api.fetchLatestSubmission());
    } catch (_) {
      // Offline: keep what the phone knows.
    }
  }

  /// Records what the backend said about the latest submission.
  void update(DaySubmission? latest) {
    final staffId = _staffId();
    if (staffId == null) {
      return;
    }
    if (latest != null && latest.isWaiting) {
      _set(SubmittedDay(staffId: staffId, submissionId: latest.id));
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
