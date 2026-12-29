import 'collector_api.dart';
import 'collector_models.dart';
import 'member_cache.dart';

/// The branch member list: the saved copy straight away, and a fresh one
/// from the backend when there's a connection.
class MemberDirectory {
  MemberDirectory({
    required this._api,
    required this._cache,
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now;

  final CollectorApi _api;
  final MemberCache _cache;
  final DateTime Function() _now;

  /// The list saved on the phone, or null if there isn't one yet.
  Future<SavedMembers?> saved() async {
    try {
      return await _cache.read();
    } catch (_) {
      // A damaged or unreadable local list is no worse than none: the
      // picker downloads a fresh one.
      return null;
    }
  }

  /// Downloads the list and saves it. Throws the API's [ApiException] when
  /// it can't; the saved copy is left as it was.
  ///
  /// With [branchId] (a manager's choice of another branch) the list is
  /// only returned: the phone keeps the own branch's list alone.
  Future<SavedMembers> refresh({String? branchId}) async {
    final members = await _api.fetchMembers(branchId: branchId);
    final savedAt = _now();
    if (branchId != null) {
      return SavedMembers(members: members, savedAt: savedAt);
    }
    try {
      await _cache.save(members, savedAt);
    } catch (_) {
      // Still usable for this session even if it couldn't be stored.
    }
    return SavedMembers(members: members, savedAt: savedAt);
  }

  /// Every branch, for a manager's choice. Throws [ApiException].
  Future<List<Branch>> branches() => _api.fetchBranches();

  /// The signed-in manager's own branch, or null. Throws [ApiException].
  Future<Branch?> ownBranch() => _api.fetchOwnBranch();

  Future<void> clear() async {
    try {
      await _cache.clear();
    } catch (_) {
      // Nothing more to do; the next sign-in replaces the list anyway.
    }
  }
}
