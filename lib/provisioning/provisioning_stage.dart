/// Where the app is in provisioning.
enum ProvisioningStage {
  /// Reading the stored config at start.
  loading,

  /// No usable config: the setup screen.
  setup,

  /// Set up for a credit union: the normal app.
  ready,
}
