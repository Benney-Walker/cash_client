part of 'member_cache.dart';

/// [MemberCache] in the app's SQLite database (owner decision 2026-11-15:
/// SQLite, through sqflite).
class SqliteMemberCache implements MemberCache {
  SqliteMemberCache(this._db);

  final AppDatabase _db;

  static const _savedAtKey = 'members_saved_at';

  Future<Database> get _database => _db.database;

  @override
  Future<SavedMembers?> read() async {
    final db = await _database;
    final meta = await db.query(
      'sync_meta',
      where: 'key = ?',
      whereArgs: [_savedAtKey],
    );
    if (meta.isEmpty) {
      return null;
    }
    final savedAt = DateTime.tryParse(meta.first['value'] as String);
    if (savedAt == null) {
      return null;
    }

    final rows = await db.rawQuery('''
      SELECT m.id, m.name, a.account_number, a.payment_type
      FROM members m
      LEFT JOIN member_accounts a ON a.member_id = m.id
      ORDER BY m.id, a.payment_type''');

    final members = <CollectorMember>[];
    int? currentId;
    String? currentName;
    var accounts = <MemberAccount>[];
    void flush() {
      if (currentId != null) {
        members.add(CollectorMember(
          name: currentName!,
          accounts: List.unmodifiable(accounts),
        ));
      }
    }

    for (final row in rows) {
      final id = row['id'] as int;
      if (id != currentId) {
        flush();
        currentId = id;
        currentName = row['name'] as String;
        accounts = <MemberAccount>[];
      }
      final number = row['account_number'] as String?;
      final type = PaymentType.fromWire(row['payment_type']);
      if (number != null && type != null) {
        accounts.add(MemberAccount(accountNumber: number, type: type));
      }
    }
    flush();
    return SavedMembers(members: List.unmodifiable(members), savedAt: savedAt);
  }

  @override
  Future<void> save(List<CollectorMember> members, DateTime savedAt) async {
    final db = await _database;
    // One transaction, so a crash halfway never leaves a mixed list.
    await db.transaction((txn) async {
      await txn.delete('member_accounts');
      await txn.delete('members');
      final batch = txn.batch();
      for (var i = 0; i < members.length; i++) {
        batch.insert('members', {'id': i, 'name': members[i].name});
        for (final account in members[i].accounts) {
          batch.insert(
            'member_accounts',
            {
              'account_number': account.accountNumber,
              'member_id': i,
              'payment_type': account.type.wireName,
            },
            // An account number the backend sent twice keeps its last row
            // rather than failing the whole save.
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
      batch.insert(
        'sync_meta',
        {'key': _savedAtKey, 'value': savedAt.toIso8601String()},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<void> clear() async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('member_accounts');
      await txn.delete('members');
      await txn.delete('sync_meta', where: 'key = ?', whereArgs: [_savedAtKey]);
    });
  }
}
