part of 'member_cache.dart';

/// The branch member list as last downloaded, and when.
@immutable
class SavedMembers {
  const SavedMembers({required this.members, required this.savedAt});

  final List<CollectorMember> members;

  /// Phone time when the list was downloaded.
  final DateTime savedAt;
}
