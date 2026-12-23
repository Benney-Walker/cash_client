part of 'device_id.dart';

/// Android's `Settings.Secure.ANDROID_ID`, and the maker and model, read in
/// `MainActivity.kt`.
class AndroidDeviceId implements DeviceIdSource {
  const AndroidDeviceId();

  static const _channel = MethodChannel('com.bynexlabs.cash_client/device');

  @override
  Future<String> read() => _readText('androidId');

  @override
  Future<String> readName() => _readText('deviceName');

  Future<String> _readText(String method) async {
    try {
      final text = await _channel.invokeMethod<String>(method);
      if (text == null || text.trim().isEmpty) {
        throw const DeviceIdUnavailable();
      }
      return text.trim();
    } on PlatformException {
      throw const DeviceIdUnavailable();
    } on MissingPluginException {
      throw const DeviceIdUnavailable();
    }
  }
}
