part of 'collector_models.dart';

enum PaymentStatus {
  pending,
  completed,
  failed,
  unknown;

  static PaymentStatus fromWire(Object? value) => switch (value) {
        'PENDING' => pending,
        'COMPLETED' => completed,
        'FAILED' => failed,
        _ => unknown,
      };

  /// As the backend writes it; null for a status the app doesn't know.
  String? get wireName => switch (this) {
        pending => 'PENDING',
        completed => 'COMPLETED',
        failed => 'FAILED',
        unknown => null,
      };
}
