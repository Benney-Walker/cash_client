part of 'device_id.dart';

/// Android's `Settings.Secure.ANDROID_ID`, read in `MainActivity.kt`.
class AndroidDeviceId implements DeviceIdSource {
  const AndroidDeviceId();

  static const _channel = MethodChannel('com.bynexlabs.cash_client/device');

  @override
  Future<String> read() async {
    try {
      final id = await _channel.invokeMethod<String>('androidId');
      if (id == null || id.trim().isEmpty) {
        throw const DeviceIdUnavailable();
      }
      return id.trim();
    } on PlatformException {
      throw const DeviceIdUnavailable();
    } on MissingPluginException {
      throw const DeviceIdUnavailable();
    }
  }
}
