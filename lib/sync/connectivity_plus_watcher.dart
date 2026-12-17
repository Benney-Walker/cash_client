part of 'sync_platform.dart';

class ConnectivityPlusWatcher implements ConnectivityWatcher {
  ConnectivityPlusWatcher([Connectivity? connectivity])
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Stream<bool> get changes => _connectivity.onConnectivityChanged.map(
        (results) => results.any((r) => r != ConnectivityResult.none),
      );
}
