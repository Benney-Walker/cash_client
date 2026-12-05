part of 'location_platform.dart';

/// Whether the app can take location readings.
enum LocationAccess {
  /// Permission given and location turned on.
  ready,

  /// Permission given, but location is turned off on the phone.
  serviceOff,

  /// Not allowed yet (never asked, or the collector said no once). Android
  /// can still ask.
  denied,

  /// The collector said no for good; only the phone's Settings can change
  /// it.
  deniedForever,
}
