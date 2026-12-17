import 'package:flutter/foundation.dart';

/// Payments left on the phone when Bynex Labs released it (owner decision,
/// 4 December 2026): they stay in that credit union's database and are
/// sent only if the phone is set up for it again.
@immutable
class KeptPaymentsNote {
  const KeptPaymentsNote({
    required this.creditUnionId,
    required this.creditUnionName,
    required this.count,
  });

  static KeptPaymentsNote? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }
    final id = json['creditUnionId'];
    final name = json['creditUnionName'];
    final count = json['count'];
    if (id is! String || name is! String || count is! int) {
      return null;
    }
    return KeptPaymentsNote(
      creditUnionId: id,
      creditUnionName: name,
      count: count,
    );
  }

  final String creditUnionId;
  final String creditUnionName;
  final int count;

  /// For the setup screen.
  String get message {
    final payments = count == 1 ? '1 payment' : '$count payments';
    final verb = count == 1 ? 'is' : 'are';
    return '$payments from $creditUnionName $verb still on this phone. '
        "They're sent only if this phone is set up for $creditUnionName "
        'again.';
  }

  Map<String, Object> toJson() => {
        'creditUnionId': creditUnionId,
        'creditUnionName': creditUnionName,
        'count': count,
      };
}
