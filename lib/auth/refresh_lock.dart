import 'dart:async';

import 'package:sqflite/sqflite.dart';

import '../collector/idempotency.dart';
import '../storage/app_database.dart';

part 'no_refresh_lock.dart';
part 'sqlite_refresh_lock.dart';

/// Lets only one part of the app refresh the session at a time.
///
/// Refresh tokens are single use (backend, 15 Nov 2026), and spending one
/// twice ends the whole session. The open app and the background sync run
/// in separate isolates with their own session managers, so they agree
/// through the shared database.
abstract interface class RefreshLock {
  /// Runs [action] while holding the lock.
  Future<T> run<T>(Future<T> Function() action);
}
