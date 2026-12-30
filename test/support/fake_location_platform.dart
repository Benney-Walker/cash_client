part of 'fakes.dart';

/// A scripted [LocationPlatform]: location allowed and on by default, with a
/// fix in Accra.
class FakeLocationPlatform implements LocationPlatform {
  FakeLocationPlatform({
    this.accessNow = LocationAccess.ready,
    this.afterRequest,
    this.fix = accraFix,
    this.battery = 80,
  });

  static const accraFix =
      LocationFix(latitude: 5.6037, longitude: -0.187, accuracyMeters: 12);

  LocationAccess accessNow;

  /// What Android's prompt leads to; null leaves [accessNow] as it is.
  LocationAccess? afterRequest;

  /// The next [currentFix]; null means no reading comes (indoors).
  LocationFix? fix;

  /// When set, [currentFix] waits for it: a reading that takes a while.
  Completer<LocationFix>? slowFix;

  /// What [lastKnownFix] gives; none by default.
  LocationFix? lastKnown;
  int? battery;

  /// Readings [currentFix] gives in turn before falling back to [fix].
  final queuedFixes = <LocationFix>[];

  /// How many fresh readings were asked for.
  int currentFixCalls = 0;

  int requests = 0;
  int appSettingsOpened = 0;
  int locationSettingsOpened = 0;
  final tracking = <StreamController<LocationFix>>[];
  final service = StreamController<bool>.broadcast();

  /// The live tracking stream, if one is listened to.
  StreamController<LocationFix>? get activeTracking {
    for (final c in tracking.reversed) {
      if (c.hasListener) {
        return c;
      }
    }
    return null;
  }

  @override
  Future<LocationAccess> access() async => accessNow;

  @override
  Future<LocationAccess> requestAccess() async {
    requests++;
    if (afterRequest != null) {
      accessNow = afterRequest!;
    }
    return accessNow;
  }

  @override
  Stream<LocationFix> trackEvery(Duration interval) {
    final controller = StreamController<LocationFix>();
    tracking.add(controller);
    return controller.stream;
  }

  @override
  Future<LocationFix> currentFix(Duration timeLimit) async {
    currentFixCalls++;
    if (queuedFixes.isNotEmpty) {
      return queuedFixes.removeAt(0);
    }
    final slow = slowFix;
    if (slow != null) {
      return slow.future;
    }
    final fix = this.fix;
    if (fix == null) {
      throw TimeoutException('no fix', timeLimit);
    }
    return fix;
  }

  @override
  Future<LocationFix?> lastKnownFix() async => lastKnown;

  @override
  Stream<bool> serviceChanges() => service.stream;

  @override
  Future<int?> batteryPercent() async => battery;

  @override
  Future<void> openAppSettings() async {
    appSettingsOpened++;
  }

  @override
  Future<void> openLocationSettings() async {
    locationSettingsOpened++;
  }
}
