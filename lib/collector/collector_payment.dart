part of 'collector_models.dart';

/// A payment as the backend returns it (`CollectorPaymentResponse`).
@immutable
class CollectorPayment {
  const CollectorPayment({
    required this.transactionId,
    required this.idempotencyKey,
    required this.type,
    required this.accountNumber,
    required this.memberName,
    required this.amount,
    required this.status,
    this.failureReason,
    this.createdAt,
    this.receivedAt,
  });

  final String transactionId;
  final String idempotencyKey;
  final PaymentType type;
  final String accountNumber;
  final String memberName;
  final Cedis amount;
  final PaymentStatus status;
  final String? failureReason;

  /// The phone's time when the payment was recorded (it decides the
  /// collector's day), read as UTC.
  final DateTime? createdAt;

  /// The server's time when it arrived.
  final DateTime? receivedAt;

  static CollectorPayment? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      return null;
    }
    final id = json['transactionId'];
    final key = json['idempotencyKey'];
    final type = PaymentType.fromWire(json['type']);
    final account = json['accountNumber'];
    final name = json['memberName'];
    final amount = Cedis.fromJson(json['amount']);
    if (id is! String ||
        key is! String ||
        type == null ||
        account is! String ||
        name is! String ||
        amount == null) {
      return null;
    }
    final reason = json['failureReason'];
    return CollectorPayment(
      transactionId: id,
      idempotencyKey: key,
      type: type,
      accountNumber: account,
      memberName: name,
      amount: amount,
      status: PaymentStatus.fromWire(json['status']),
      failureReason: reason is String ? reason : null,
      createdAt: _time(json['createdAt']),
      receivedAt: _time(json['receivedAt']),
    );
  }

  static DateTime? _time(Object? value) => parseServerTime(value);

  /// The same shape [fromJson] reads, for keeping on the phone.
  Map<String, Object?> toJson() => {
        'transactionId': transactionId,
        'idempotencyKey': idempotencyKey,
        'type': type.wireName,
        'accountNumber': accountNumber,
        'memberName': memberName,
        'amount': amount.toDecimalString(),
        'status': status.wireName,
        'failureReason': failureReason,
        'createdAt': createdAt?.toUtc().toIso8601String(),
        'receivedAt': receivedAt?.toUtc().toIso8601String(),
      };
}
