part of 'fakes.dart';

/// In-memory [LocationStore] for tests.
class MemoryLocationStore implements LocationStore {
  final rows = <({String staffId, LocationPoint point, DateTime? sentAt})>[];
  int _nextId = 1;

  /// Makes [add] fail, as a full disk would.
  bool failAdds = false;

  List<LocationPoint> get points => [for (final r in rows) r.point];

  @override
  Future<void> add(String staffId, LocationPoint point) async {
    if (failAdds) {
      throw StateError('disk full');
    }
    rows.add((
      staffId: staffId,
      point: LocationPoint(
        id: _nextId++,
        latitude: point.latitude,
        longitude: point.longitude,
        accuracyMeters: point.accuracyMeters,
        batteryPercent: point.batteryPercent,
        trigger: point.trigger,
        paymentKey: point.paymentKey,
        recordedAt: point.recordedAt,
      ),
      sentAt: null,
    ));
    if (point.trigger == LocationTrigger.every5Min) {
      _keepLatestTracked(staffId);
    }
  }

  void _keepLatestTracked(String staffId) {
    final tracked = [
      for (final r in rows)
        if (r.staffId == staffId && r.point.trigger == LocationTrigger.every5Min)
          r,
    ]..sort((a, b) => b.point.recordedAt.compareTo(a.point.recordedAt));
    final dropped =
        tracked.skip(LocationStore.keptTrackedPoints).map((r) => r.point.id);
    rows.removeWhere((r) => dropped.contains(r.point.id));
  }

  @override
  Future<List<LocationPoint>> unsent(String staffId, {int limit = 500}) async {
    final unsent = [
      for (final r in rows)
        if (r.staffId == staffId &&
            r.sentAt == null &&
            r.point.trigger == LocationTrigger.payment)
          r.point,
    ]..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    return unsent.take(limit).toList();
  }

  @override
  Future<void> markSent(List<int> ids, DateTime at) async {
    for (var i = 0; i < rows.length; i++) {
      final r = rows[i];
      if (ids.contains(r.point.id)) {
        rows[i] = (staffId: r.staffId, point: r.point, sentAt: at);
      }
    }
  }

  @override
  Future<void> remove(List<int> ids) async {
    rows.removeWhere((r) => ids.contains(r.point.id));
  }

  @override
  Future<DateTime?> latestRecordedAt(String staffId) async {
    DateTime? latest;
    for (final r in rows) {
      if (r.staffId != staffId) {
        continue;
      }
      if (latest == null || r.point.recordedAt.isAfter(latest)) {
        latest = r.point.recordedAt;
      }
    }
    return latest;
  }

  @override
  Future<LocationPoint?> latest(String staffId) async {
    LocationPoint? latest;
    for (final r in rows) {
      if (r.staffId != staffId) {
        continue;
      }
      if (latest == null || !r.point.recordedAt.isBefore(latest.recordedAt)) {
        latest = r.point;
      }
    }
    return latest;
  }

  @override
  Future<void> pruneSent(DateTime before) async {
    rows.removeWhere((r) => r.sentAt != null && r.sentAt!.isBefore(before));
  }
}
