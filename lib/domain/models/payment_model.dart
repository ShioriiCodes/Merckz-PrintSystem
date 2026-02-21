/// Payment method (aligned with schema: cash | gcash | bank).
enum PaymentMethod {
  cash,
  gcash,
  bank,
}

/// Payment domain model. Fields match Firestore subcollection schema.
class PaymentModel {
  const PaymentModel({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.method,
    required this.paidAt,
    required this.recordedByUid,
    this.note,
  });

  final String id;
  final String orderId;
  final num amount;
  final PaymentMethod method;
  final DateTime paidAt;
  final String recordedByUid;
  final String? note;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'orderId': orderId,
      'amount': amount,
      'method': method.name,
      'paidAt': paidAt.toIso8601String(),
      'recordedByUid': recordedByUid,
      if (note != null && note!.isNotEmpty) 'note': note,
    };
  }

  static PaymentModel fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'] as String,
      orderId: map['orderId'] as String,
      amount: (map['amount'] as num),
      method: _parseMethod(map['method']),
      paidAt: DateTime.parse(map['paidAt'] as String),
      recordedByUid: map['recordedByUid'] as String,
      note: map['note'] as String?,
    );
  }

  static PaymentMethod _parseMethod(dynamic v) {
    if (v == null) return PaymentMethod.cash;
    final s = v.toString().toLowerCase();
    switch (s) {
      case 'gcash':
        return PaymentMethod.gcash;
      case 'bank':
        return PaymentMethod.bank;
      default:
        return PaymentMethod.cash;
    }
  }

  static String methodLabel(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.gcash:
        return 'GCash';
      case PaymentMethod.bank:
        return 'Bank';
    }
  }
}
