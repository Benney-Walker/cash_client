part of 'fakes.dart';

/// The phone's device ID, without the Android platform channel.
class FakeDeviceId implements DeviceIdSource {
  const FakeDeviceId([this.id = 'test-phone-1']);

  /// What [readName] answers.
  static const name = 'samsung SM-A155F';

  /// Null makes [read] fail as a phone without an ID would.
  final String? id;

  @override
  Future<String> read() async {
    final id = this.id;
    if (id == null) {
      throw const DeviceIdUnavailable();
    }
    return id;
  }

  @override
  Future<String> readName() async => name;
}
