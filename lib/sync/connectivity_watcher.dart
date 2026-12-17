part of 'sync_platform.dart';

/// Says when the phone gets a network connection.
abstract interface class ConnectivityWatcher {
  /// True when a network is available. It doesn't prove the backend can be
  /// reached; the sync finds that out.
  Stream<bool> get changes;
}
