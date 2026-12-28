/// What went wrong talking to the company backend (company backend session
/// log, Part C.1.3).
enum ProvisioningProblem {
  /// `INVALID_SETUP_CODE` (activation 400): no credit union has this code.
  invalidSetupCode,

  /// `INVALID_REGISTRATION_TOKEN` (activation 401): the registration token expired or is invalid.
  invalidToken,

  /// `CREDIT_UNION_INACTIVE` (activation 403): the credit union is deactivated.
  creditUnionInactive,

  /// `DEVICE_ALREADY_TIED` (activation 409): tied to a different credit union.
  deviceAlreadyTied,

  /// `INVALID_CONFIG` (status check 401): the stored config is tampered, foreign or unknown.
  invalidConfig,

  /// 400 with a field message: a field failed validation.
  validation,

  /// No connection, a timeout or a 5xx.
  unreachable,

  /// Anything else, including an answer the app can't read.
  unexpected,
}
