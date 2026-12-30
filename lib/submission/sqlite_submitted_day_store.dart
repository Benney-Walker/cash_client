part of 'day_closure.dart';

/// [SubmittedDayStore] as a row in the database's `sync_meta` table.
class SqliteSubmittedDayStore implements SubmittedDayStore {
  SqliteSubmittedDayStore(this._db);

  final AppDatabase _db;

  static const _key = 'day_submitted';

  @override
  Future<SubmittedDay?> read() async {
    final db = await _db.database;
    final rows = await db.query(
      'sync_meta',
      where: 'key = ?',
      whereArgs: [_key],
    );
    if (rows.isEmpty) {
      return null;
    }
    try {
      final json = jsonDecode(rows.first['value'] as String);
      final staffId = json is Map ? json['staffId'] : null;
      final submissionId = json is Map ? json['submissionId'] : null;
      if (staffId is! String || submissionId is! String) {
        return null;
      }
      return SubmittedDay(
        staffId: staffId,
        submissionId: submissionId,
        collectionDate: DaySubmission.parseDate(json['collectionDate']),
      );
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> save(SubmittedDay day) async {
    final db = await _db.database;
    await db.insert(
      'sync_meta',
      {
        'key': _key,
        'value': jsonEncode({
          'staffId': day.staffId,
          'submissionId': day.submissionId,
          'collectionDate': _dateText(day.collectionDate),
        }),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static String? _dateText(DateTime? date) => date == null
      ? null
      : '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';

  @override
  Future<void> clear() async {
    final db = await _db.database;
    await db.delete('sync_meta', where: 'key = ?', whereArgs: [_key]);
  }
}
