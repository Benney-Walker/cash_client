part of 'payment_sync.dart';

/// What one sync did.
@immutable
class SyncReport {
  const SyncReport({
    this.sent = 0,
    this.newlyRefused = 0,
    this.stillRefused = 0,
    this.offline = false,
  });

  static const nothing = SyncReport();

  /// Payments the backend saved.
  final int sent;

  /// Payments refused for the first time.
  final int newlyRefused;

  /// Payments refused before and refused again.
  final int stillRefused;

  /// The sync stopped early because the backend couldn't be reached (or the
  /// session had ended); what's left goes next time.
  final bool offline;
}
