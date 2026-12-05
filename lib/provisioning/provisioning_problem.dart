/// What went wrong talking to the company backend (API spec sections 3, 4
/// and 7).
enum ProvisioningProblem {
  /// 400 `INVALID_SETUP_CODE`: no credit union has this code.
  invalidSetupCode,

  /// 401 `INVALID_TOKEN`: the registration token expired or is invalid.
  invalidToken,

  /// 403 `CREDIT_UNION_INACTIVE`: the credit union is deactivated.
  creditUnionInactive,

  /// 409 `DEVICE_ALREADY_TIED`: tied to a different credit union.
  deviceAlreadyTied,

  /// 401 `INVALID_CONFIG`: the stored config is tampered or foreign.
  invalidConfig,

  /// 409 without a code: two activations at the same moment.
  conflict,

  /// 400 without a code: a field failed validation.
  validation,

  /// No connection, a timeout or a 5xx.
  unreachable,

  /// Anything else, including an answer the app can't read.
  unexpected,
}
