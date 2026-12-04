import 'provisioning_problem.dart';

/// A failed call to the company backend, with the message for the screen.
class ProvisioningFailure implements Exception {
  const ProvisioningFailure(this.problem, {this.detail});

  static const _invalidSetupCodeMessage =
      "That setup code isn't valid. Check it with your credit union.";
  static const _inactiveMessage =
      "This credit union's account isn't active. Contact Bynex Labs.";
  static const _alreadyTiedMessage =
      'This phone is already set up for another credit union. Contact '
      'Bynex Labs to release it.';
  static const _unreachableMessage =
      "Can't reach the setup server. Check your connection and try again.";
  static const _genericMessage =
      "This phone couldn't be set up. Try again, and contact Bynex Labs if "
      'it keeps happening.';

  final ProvisioningProblem problem;

  /// The backend's field message for a validation failure, when it sent
  /// one.
  final String? detail;

  /// What the setup screen shows (API spec section 3).
  String get userMessage => switch (problem) {
        ProvisioningProblem.invalidSetupCode => _invalidSetupCodeMessage,
        ProvisioningProblem.creditUnionInactive => _inactiveMessage,
        ProvisioningProblem.deviceAlreadyTied => _alreadyTiedMessage,
        ProvisioningProblem.unreachable => _unreachableMessage,
        ProvisioningProblem.validation => detail ?? _genericMessage,
        ProvisioningProblem.invalidToken ||
        ProvisioningProblem.invalidConfig ||
        ProvisioningProblem.conflict ||
        ProvisioningProblem.unexpected =>
          _genericMessage,
      };

  @override
  String toString() => 'ProvisioningFailure($problem${detail == null ? '' : ': $detail'})';
}
