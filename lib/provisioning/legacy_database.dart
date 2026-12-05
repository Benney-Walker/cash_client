import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'credit_union_config.dart';

/// The database from before credit unions had their own (`cash_client.db`).
/// The first credit union this phone is set up for takes it over, so
/// payments recorded before the update aren't lost.
abstract final class LegacyDatabase {
  /// SQLite's side files, moved with the database.
  static const _sideFileSuffixes = ['', '-journal', '-wal', '-shm'];

  /// Renames the old database to [fileName] if it still exists and
  /// [fileName] doesn't.
  static Future<void> adoptInto(String fileName) async {
    if (fileName == CreditUnionConfig.legacyDatabaseFileName) {
      return;
    }
    final folder = await getDatabasesPath();
    final legacy = File(p.join(folder, CreditUnionConfig.legacyDatabaseFileName));
    final target = File(p.join(folder, fileName));
    if (!await legacy.exists() || await target.exists()) {
      return;
    }
    for (final suffix in _sideFileSuffixes) {
      final from = File('${legacy.path}$suffix');
      if (await from.exists()) {
        await from.rename('${target.path}$suffix');
      }
    }
  }
}
