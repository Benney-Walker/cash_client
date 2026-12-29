part of 'location_platform.dart';

/// [LocationPlatform] on the phone, through geolocator and battery_plus.
class DeviceLocationPlatform implements LocationPlatform {
  DeviceLocationPlatform({Battery? battery}) : _battery = battery ?? Battery();

  final Battery _battery;

  @override
  Future<LocationAccess> access() async {
    final permission = await Geolocator.checkPermission();
    switch (permission) {
      case LocationPermission.deniedForever:
        return LocationAccess.deniedForever;
      case LocationPermission.denied:
      case LocationPermission.unableToDetermine:
        return LocationAccess.denied;
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        break;
    }
    return await Geolocator.isLocationServiceEnabled()
        ? LocationAccess.ready
        : LocationAccess.serviceOff;
  }

  @override
  Future<LocationAccess> requestAccess() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      await Geolocator.requestPermission();
    }
    return access();
  }

  @override
  Stream<LocationFix> trackEvery(Duration interval) {
    return Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
        intervalDuration: interval,
        // "While using the app" permission is enough: the service is
        // started while the app is open, and keeps running when it's closed.
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'Penco Collector',
          notificationText: 'Recording your location while you collect',
          notificationChannelName: 'Location while collecting',
          notificationIcon:
              AndroidResource(name: 'ic_launcher', defType: 'mipmap'),
          enableWakeLock: true,
          setOngoing: true,
        ),
      ),
    ).map(_fix);
  }

  @override
  Future<LocationFix> currentFix(Duration timeLimit) async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: timeLimit,
      ),
    );
    return _fix(position);
  }

  @override
  Future<LocationFix?> lastKnownFix() async {
    final position = await Geolocator.getLastKnownPosition();
    if (position == null) {
      return null;
    }
    final fix = _fix(position);
    return LocationFix(
      latitude: fix.latitude,
      longitude: fix.longitude,
      accuracyMeters: fix.accuracyMeters,
      takenAt: position.timestamp.toUtc(),
    );
  }

  @override
  Stream<bool> serviceChanges() => Geolocator.getServiceStatusStream()
      .map((status) => status == ServiceStatus.enabled);

  @override
  Future<int?> batteryPercent() async {
    try {
      final level = await _battery.batteryLevel;
      return level < 0 || level > 100 ? null : level;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  static LocationFix _fix(Position position) => LocationFix(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy < 0 ? 0 : position.accuracy,
      );
}
