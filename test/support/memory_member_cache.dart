part of 'fakes.dart';

/// In-memory [MemberCache] for tests.
class MemoryMemberCache implements MemberCache {
  MemoryMemberCache([this.saved]);

  SavedMembers? saved;
  int clears = 0;

  @override
  Future<SavedMembers?> read() async => saved;

  @override
  Future<void> save(List<CollectorMember> members, DateTime savedAt) async =>
      saved = SavedMembers(members: members, savedAt: savedAt);

  @override
  Future<void> clear() async {
    clears++;
    saved = null;
  }
}
