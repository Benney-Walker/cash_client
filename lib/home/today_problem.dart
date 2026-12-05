part of 'today.dart';

/// Why the server's figures couldn't be downloaded last time.
enum TodayProblem {
  none,

  /// No connection (or a timeout).
  offline,

  /// The server answered with an error.
  failed,
}
