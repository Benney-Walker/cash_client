/// Whether the company backend still ties this phone to its credit union
/// (API spec section 4).
enum DeviceStatus {
  active,

  /// Released by Bynex Labs, or the config belongs to an older install.
  released,

  /// The credit union was deactivated by Bynex Labs: the config is kept and
  /// the suspended screen shown (company backend doc, Part 3.4).
  suspended,
}
