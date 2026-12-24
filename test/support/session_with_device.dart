part of 'fakes.dart';

extension SessionWithDevice on AuthSession {
  /// This session as if signed in on the phone [deviceId].
  AuthSession withDevice(String deviceId) => AuthSession(
        staffId: staffId,
        staffName: staffName,
        roles: roles,
        accessToken: accessToken,
        refreshToken: refreshToken,
        deviceId: deviceId,
      );
}
