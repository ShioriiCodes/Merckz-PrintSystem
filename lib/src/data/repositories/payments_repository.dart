import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentDoc {
  const PaymentDoc({
    required this.id,
    required this.data,
  });

  final String id;
  final Map<String, dynamic> data;

  double get amount => (data['amount'] is num) ? (data['amount'] as num).toDouble() : 0;
  String get method => (data['method'] as String?) ?? '';
  String get recordedByUid => (data['recordedByUid'] as String?) ?? '';
  String get note => (data['note'] as String?) ?? '';

  Timestamp? get paidAt {
    final v = data['paidAt'];
    return v is Timestamp ? v : null;
  }

  factory PaymentDoc.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snap,
  ) {
    return PaymentDoc(
      id: snap.id,
      data: snap.data() ?? const <String, dynamic>{},
    );
  }
}

class PaymentsRepository {
  PaymentsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<PaymentDoc>> watchPayments({
    required String orderId,
    int limit = 50,
  }) {
    return _firestore
        .collection('orders')
        .doc(orderId)
        .collection('payments')
        .orderBy('paidAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(PaymentDoc.fromSnapshot).toList());
  }
}

