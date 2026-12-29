part of 'collector_models.dart';

/// A branch of the credit union, as `GET /api/v1/branches` lists it:
/// `{id, name}`. Managers choose one to record for another branch's
/// members (banking backend PR #44, Ben's design A, 29 Dec 2026).
@immutable
class Branch {
  const Branch({required this.id, required this.name});

  /// The backend's UUID.
  final String id;
  final String name;

  /// Parses one `{id, name}` entry; null if it's malformed.
  static Branch? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }
    final id = json['id'];
    final name = json['name'];
    if (id is! String || id.isEmpty || name is! String) {
      return null;
    }
    return Branch(id: id, name: name);
  }

  @override
  bool operator ==(Object other) => other is Branch && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
