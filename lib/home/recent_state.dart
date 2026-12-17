part of 'today.dart';

/// Where a payment in home's list stands.
enum RecentState {
  /// On the phone: held for its 5 minutes, or waiting for a connection.
  onPhone,

  /// On the phone, refused by the server.
  refused,

  completed,
  failed,

  /// A status from the server the app doesn't know (or PENDING).
  other,
}
