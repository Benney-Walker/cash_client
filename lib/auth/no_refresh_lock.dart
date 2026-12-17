part of 'refresh_lock.dart';

/// No locking, for tests and for code that has only one session manager.
class NoRefreshLock implements RefreshLock {
  const NoRefreshLock();

  @override
  Future<T> run<T>(Future<T> Function() action) => action();
}
