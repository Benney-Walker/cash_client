part of 'outbox_store.dart';

/// [OutboxStore] in the app's SQLite database.
class SqliteOutboxStore implements OutboxStore {
  /// Every payment on the phone, any collector's, held, waiting or refused.
  Future<int> countAll() async {
    final db = await _db.database;
    final rows = await db.rawQuery('SELECT COUNT(*) AS waiting FROM outbox');
    final count = rows.isEmpty ? null : rows.first['waiting'];
    return count is int ? count : 0;
  }

  SqliteOutboxStore(this._db);

  final AppDatabase _db;

  static const _table = 'outbox';

  @override
  Future<void> add(OutboxPayment payment) async {
    final db = await _db.database;
    await db.insert(
      _table,
      {
        'idempotency_key': payment.idempotencyKey,
        'staff_id': payment.staffId,
        'member_name': payment.memberName,
        'account_number': payment.accountNumber,
        'payment_type': payment.type.wireName,
        'amount_pesewas': payment.amount.pesewas,
        'description': payment.note,
        'recorded_at': _text(payment.createdAt),
        'updated_at': _text(payment.updatedAt),
      },
      // The same key twice is the same payment; keep the first copy.
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  @override
  Future<List<OutboxPayment>> list(String staffId) async {
    final db = await _db.database;
    final rows = await db.query(
      _table,
      where: 'staff_id = ?',
      whereArgs: [staffId],
      orderBy: 'recorded_at, idempotency_key',
    );
    return [
      for (final row in rows)
        if (_fromRow(row) case final payment?) payment,
    ];
  }

  @override
  Future<bool> claim(String idempotencyKey, DateTime now, DateTime until) async {
    final db = await _db.database;
    // One statement, so SQLite decides atomically which caller gets it.
    final changed = await db.rawUpdate(
      'UPDATE $_table SET claimed_until = ? '
      'WHERE idempotency_key = ? '
      'AND (claimed_until IS NULL OR claimed_until < ?)',
      [_text(until), idempotencyKey, _text(now)],
    );
    return changed == 1;
  }

  @override
  Future<void> remove(String idempotencyKey) async {
    final db = await _db.database;
    await db.delete(
      _table,
      where: 'idempotency_key = ?',
      whereArgs: [idempotencyKey],
    );
  }

  @override
  Future<bool> correct(
    String idempotencyKey, {
    required PaymentType type,
    required String accountNumber,
    required Cedis amount,
    required DateTime updatedAt,
  }) async {
    final db = await _db.database;
    // One statement, so a sync claiming it at the same moment can't send the
    // old amount while this writes the new one: only an unclaimed, unrefused
    // payment still inside its 5 minutes changes.
    final changed = await db.rawUpdate(
      'UPDATE $_table SET payment_type = ?, account_number = ?, '
      'amount_pesewas = ?, updated_at = ? '
      'WHERE idempotency_key = ? AND refusal_reason IS NULL '
      'AND (claimed_until IS NULL OR claimed_until < ?) '
      'AND recorded_at > ?',
      [
        type.wireName,
        accountNumber,
        amount.pesewas,
        _text(updatedAt),
        idempotencyKey,
        _text(updatedAt),
        _text(updatedAt.subtract(holdWindow)),
      ],
    );
    return changed == 1;
  }

  @override
  Future<void> markTried(String idempotencyKey, DateTime at) async {
    final db = await _db.database;
    await db.update(
      _table,
      {'last_tried_at': _text(at), 'claimed_until': null},
      where: 'idempotency_key = ?',
      whereArgs: [idempotencyKey],
    );
  }

  @override
  Future<bool> markRefused(
    String idempotencyKey,
    String reason,
    DateTime at,
  ) async {
    final db = await _db.database;
    return db.transaction((txn) async {
      final rows = await txn.query(
        _table,
        columns: ['notified', 'refused_at'],
        where: 'idempotency_key = ?',
        whereArgs: [idempotencyKey],
      );
      if (rows.isEmpty) {
        return false;
      }
      final firstTime = rows.first['notified'] == 0;
      await txn.update(
        _table,
        {
          'refusal_reason': reason,
          'refused_at': rows.first['refused_at'] ?? _text(at),
          'last_tried_at': _text(at),
          'notified': 1,
          'claimed_until': null,
        },
        where: 'idempotency_key = ?',
        whereArgs: [idempotencyKey],
      );
      return firstTime;
    });
  }

  static String _text(DateTime time) => time.toUtc().toIso8601String();

  static DateTime? _time(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;

  static OutboxPayment? _fromRow(Map<String, Object?> row) {
    final type = PaymentType.fromWire(row['payment_type']);
    final createdAt = _time(row['recorded_at']);
    final pesewas = row['amount_pesewas'];
    if (type == null || createdAt == null || pesewas is! int) {
      return null;
    }
    return OutboxPayment(
      idempotencyKey: row['idempotency_key'] as String,
      staffId: row['staff_id'] as String,
      memberName: row['member_name'] as String,
      accountNumber: row['account_number'] as String,
      type: type,
      amount: Cedis.pesewas(pesewas),
      note: row['description'] as String?,
      createdAt: createdAt,
      updatedAt: _time(row['updated_at']),
      refusalReason: row['refusal_reason'] as String?,
      refusedAt: _time(row['refused_at']),
      lastTriedAt: _time(row['last_tried_at']),
    );
  }
}
