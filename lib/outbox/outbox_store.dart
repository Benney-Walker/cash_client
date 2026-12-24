import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../collector/collector_models.dart';
import '../common/money.dart';
import '../storage/app_database.dart';

part 'outbox_payment.dart';
part 'sqlite_outbox_store.dart';

/// Where outbox payments live. Every call is safe to make from the app and
/// from the background sync at the same time.
abstract interface class OutboxStore {
  Future<void> add(OutboxPayment payment);

  /// [staffId]'s payments, oldest first.
  Future<List<OutboxPayment>> list(String staffId);

  /// Takes [idempotencyKey] for sending until [until], unless someone else
  /// (the other of app and background sync) holds it. Returns false when
  /// it's taken or gone. Holding it stops the two from sending the same
  /// payment at the same moment; a crash just lets the hold run out.
  Future<bool> claim(String idempotencyKey, DateTime now, DateTime until);

  /// The backend has it: forget it.
  Future<void> remove(String idempotencyKey);

  /// A correction inside the 5 minutes: the account (and so the type) and
  /// the amount, with [updatedAt] the phone time of the change. Returns
  /// false when it's too late: the 5 minutes are up, it's being sent, or
  /// it's gone.
  Future<bool> correct(
    String idempotencyKey, {
    required PaymentType type,
    required String accountNumber,
    required Cedis amount,
    required DateTime updatedAt,
  });

  /// It didn't get through (no connection, timeout, server fault). Keeps
  /// any earlier refusal.
  Future<void> markTried(String idempotencyKey, DateTime at);

  /// The backend refused it. Returns true the first time this payment is
  /// refused, so the collector is notified once, not on every retry.
  Future<bool> markRefused(String idempotencyKey, String reason, DateTime at);
}
