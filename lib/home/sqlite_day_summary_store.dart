part of 'today.dart';

/// [DaySummaryStore] as a row in the database's `sync_meta` table.
class SqliteDaySummaryStore implements DaySummaryStore {
  SqliteDaySummaryStore(this._db);

  final AppDatabase _db;

  static const _key = 'day_summary';

  @override
  Future<SavedDaySummary?> read() async {
    final db = await _db.database;
    final rows =
        await db.query('sync_meta', where: 'key = ?', whereArgs: [_key]);
    if (rows.isEmpty) {
      return null;
    }
    try {
      final json = jsonDecode(rows.first['value'] as String);
      if (json is! Map<String, dynamic>) {
        return null;
      }
      final staffId = json['staffId'];
      final fetchedAt = parseServerTime(json['fetchedAt']);
      final summary = CollectorDaySummary.fromJson(json['summary']);
      if (staffId is! String || fetchedAt == null || summary == null) {
        return null;
      }
      return SavedDaySummary(
        staffId: staffId,
        fetchedAt: fetchedAt,
        summary: summary,
      );
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> save(SavedDaySummary saved) async {
    final db = await _db.database;
    await db.insert(
      'sync_meta',
      {
        'key': _key,
        'value': jsonEncode({
          'staffId': saved.staffId,
          'fetchedAt': saved.fetchedAt.toUtc().toIso8601String(),
          'summary': saved.summary.toJson(),
        }),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> clear() async {
    final db = await _db.database;
    await db.delete('sync_meta', where: 'key = ?', whereArgs: [_key]);
  }
}
