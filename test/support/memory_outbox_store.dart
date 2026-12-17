part of 'fakes.dart';

/// In-memory [OutboxStore] for tests, with the same rules as the SQLite
/// one: claims, notify-once refusals.
class MemoryOutboxStore implements OutboxStore {
  MemoryOutboxStore([List<OutboxPayment> payments = const []]) {
    for (final p in payments) {
      rows[p.idempotencyKey] = _Row(p);
    }
  }

  final rows = <String, _Row>{};

  List<OutboxPayment> get all => [for (final r in rows.values) r.payment];

  @override
  Future<void> add(OutboxPayment payment) async {
    rows.putIfAbsent(payment.idempotencyKey, () => _Row(payment));
  }

  @override
  Future<List<OutboxPayment>> list(String staffId) async {
    final mine = [
      for (final r in rows.values)
        if (r.payment.staffId == staffId) r.payment,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return mine;
  }

  @override
  Future<bool> claim(String key, DateTime now, DateTime until) async {
    final row = rows[key];
    if (row == null) {
      return false;
    }
    final held = row.claimedUntil;
    if (held != null && !held.isBefore(now)) {
      return false;
    }
    row.claimedUntil = until;
    return true;
  }

  @override
  Future<void> remove(String key) async {
    rows.remove(key);
  }

  @override
  Future<bool> correct(
    String key, {
    required PaymentType type,
    required String accountNumber,
    required Cedis amount,
    required DateTime updatedAt,
  }) async {
    final row = rows[key];
    if (row == null || row.payment.isRefused) {
      return false;
    }
    final held = row.claimedUntil;
    if (held != null && !held.isBefore(updatedAt)) {
      return false;
    }
    if (!row.payment.isCorrectable(updatedAt)) {
      return false;
    }
    final p = row.payment;
    row.payment = OutboxPayment(
      idempotencyKey: p.idempotencyKey,
      staffId: p.staffId,
      memberName: p.memberName,
      accountNumber: accountNumber,
      type: type,
      amount: amount,
      note: p.note,
      createdAt: p.createdAt,
      updatedAt: updatedAt,
    );
    return true;
  }

  @override
  Future<void> markTried(String key, DateTime at) async {
    final row = rows[key];
    if (row == null) {
      return;
    }
    row.payment = _copy(row.payment, lastTriedAt: at);
    row.claimedUntil = null;
  }

  @override
  Future<bool> markRefused(String key, String reason, DateTime at) async {
    final row = rows[key];
    if (row == null) {
      return false;
    }
    final firstTime = !row.notified;
    row.notified = true;
    row.claimedUntil = null;
    row.payment = _copy(
      row.payment,
      refusalReason: reason,
      refusedAt: row.payment.refusedAt ?? at,
      lastTriedAt: at,
    );
    return firstTime;
  }

  static OutboxPayment _copy(
    OutboxPayment p, {
    String? refusalReason,
    DateTime? refusedAt,
    DateTime? lastTriedAt,
  }) =>
      OutboxPayment(
        idempotencyKey: p.idempotencyKey,
        staffId: p.staffId,
        memberName: p.memberName,
        accountNumber: p.accountNumber,
        type: p.type,
        amount: p.amount,
        note: p.note,
        createdAt: p.createdAt,
        updatedAt: p.updatedAt,
        refusalReason: refusalReason ?? p.refusalReason,
        refusedAt: refusedAt ?? p.refusedAt,
        lastTriedAt: lastTriedAt ?? p.lastTriedAt,
      );
}
