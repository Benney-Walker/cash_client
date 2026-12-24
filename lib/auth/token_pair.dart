part of 'auth_api.dart';

/// What a refresh returns: a new access token, and the refresh token to use
/// next time (the one sent is used up).
class TokenPair {
  const TokenPair({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;
}
