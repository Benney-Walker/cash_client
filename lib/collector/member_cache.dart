import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../storage/app_database.dart';
import 'collector_models.dart';

part 'saved_members.dart';
part 'sqlite_member_cache.dart';

/// Keeps the branch member list on the phone, so collectors can look up
/// members without a connection (app spec 2.2).
///
/// It holds only what the backend sends collectors: names and savings and
/// shares account numbers. It's cleared when the session ends.
abstract interface class MemberCache {
  Future<SavedMembers?> read();

  /// Replaces the whole list.
  Future<void> save(List<CollectorMember> members, DateTime savedAt);
  Future<void> clear();
}

/// Picks members by name or account number, for the member picker.
List<CollectorMember> searchMembers(
  List<CollectorMember> members,
  String query,
) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) {
    return members;
  }
  return [
    for (final member in members)
      if (member.name.toLowerCase().contains(q) ||
          member.accounts.any((a) => a.accountNumber.contains(q)))
        member,
  ];
}
