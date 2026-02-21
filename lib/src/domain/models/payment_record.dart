import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.amount,
    required this.method, // "cash" | "gcash" | "bank"
    required this.paidAt,
    required this.recordedByUid,
    required this.note,
  });

  final String id;
  final double amount;
  final String method;
  final Timestamp paidAt;
  final String recordedByUid;
  final String? note;

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'amount': amount,
      'method': method,
      'paidAt': paidAt,
      'recordedByUid': recordedByUid,
      if (note != null && note!.trim().isNotEmpty) 'note': note!.trim(),
    };
  }

  factory PaymentRecord.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Payment doc has no data.');
    }
    final paidAt = data['paidAt'];
    if (paidAt is! Timestamp) {
      throw FormatException('paidAt must be a Firestore Timestamp.');
    }
    return PaymentRecord(
      id: doc.id,
      amount: (data['amount'] as num).toDouble(),
      method: (data['method'] as String?) ?? '',
      paidAt: paidAt,
      recordedByUid: (data['recordedByUid'] as String?) ?? '',
      note: data['note'] as String?,
    );
  }
}

