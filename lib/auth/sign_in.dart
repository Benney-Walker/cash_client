import '../api/api_exception.dart';
import 'device_id.dart';

/// Thrown when an account with none of the mobile app's roles (collector,
/// agent, manager) signs in.
class NoMobileRoleException implements Exception {
  const NoMobileRoleException();
}

const _noMobileRoleMessage = "This account can't use the mobile app.";

/// What to tell the collector when sign-in fails.
String signInErrorMessage(Object error) {
  if (error is NoMobileRoleException) {
    return _noMobileRoleMessage;
  }
  if (error is DeviceIdUnavailable) {
    return "Couldn't read this phone's ID, which signing in needs. Restart the "
        'app and try again.';
  }
  if (error is ApiException) {
    return switch (error.failure) {
      ApiFailure.unauthorized => 'Wrong staff ID or password.',
      // A collector whose day was approved ("…You can sign in again
      // tomorrow"), a phone tied to someone else, a locked account: the
      // backend's own message says which.
      ApiFailure.forbidden => error.message ?? _noMobileRoleMessage,
      ApiFailure.serviceSuspended =>
        "This credit union's access is suspended. Contact Bynex Labs.",
      ApiFailure.notFound || ApiFailure.conflict =>
        error.message ?? 'Sign-in failed. Try again.',
      ApiFailure.network =>
        "Couldn't reach the server. Check your connection and try again.",
      ApiFailure.validation =>
        error.message ?? 'Check your staff ID and password.',
      ApiFailure.server =>
        'The server had a problem. Try again in a few minutes.',
      ApiFailure.notConfigured =>
        'This build has no server address. It needs to be rebuilt with API_BASE_URL.',
      ApiFailure.unexpectedResponse =>
        "The server sent a response the app didn't understand. Try again.",
    };
  }
  return 'Something went wrong. Try again.';
}
