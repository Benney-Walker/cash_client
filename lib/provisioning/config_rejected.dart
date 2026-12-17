/// A config that failed a check (`ConfigVerifier`): it's treated as missing
/// and the phone is set up again.
class ConfigRejected implements Exception {
  const ConfigRejected(this.reason);

  /// For logs; never shown to the collector.
  final String reason;

  @override
  String toString() => 'Config rejected: $reason';
}
