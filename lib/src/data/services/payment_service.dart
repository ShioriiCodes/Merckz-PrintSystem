import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/payment_record.dart';

class PaymentService {
  PaymentService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const _validMethods = <String>{'cash', 'gcash', 'bank'};
  static const _validPaymentStatus = <String>{'unpaid', 'partial', 'paid'};

  Future<void> addPayment({
    required String orderId,
    required double amount,
    required String method,
    String? note,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw Exception('You must be signed in to record a payment.');
    }
    if (orderId.trim().isEmpty) {
      throw Exception('Invalid order ID.');
    }
    if (amount.isNaN || amount.isInfinite || amount <= 0) {
      throw Exception('Payment amount must be greater than 0.');
    }

    final m = method.trim().toLowerCase();
    if (!_validMethods.contains(m)) {
      throw Exception('Invalid payment method. Use cash, gcash, or bank.');
    }

    final orderRef = _firestore.collection('orders').doc(orderId);
    final paymentRef = orderRef.collection('payments').doc(); // Auto ID
    final now = Timestamp.now();

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(orderRef);
      if (!snap.exists) {
        throw Exception('Order not found.');
      }

      final data = snap.data();
      if (data == null) {
        throw Exception('Order data is invalid.');
      }

      final totalAmount = _readNumber(data, 'totalAmount');
      final paidAmount = _readNumber(data, 'paidAmount');
      final balance = _readNumber(data, 'balance');

      if (totalAmount < 0 || paidAmount < 0 || balance < 0) {
        throw Exception('Order amounts are invalid.');
      }

      final invariantDiff = (paidAmount + balance) - totalAmount;
      if (invariantDiff.abs() > 0.01) {
        throw Exception('Order totals are inconsistent. Please contact admin.');
      }

      if (amount > balance + 0.0001) {
        throw Exception('Amount exceeds remaining balance.');
      }

      final newPaid = paidAmount + amount;
      var newBalance = totalAmount - newPaid;

      if (newBalance < -0.01) {
        throw Exception('Payment would result in a negative balance.');
      }
      if (newBalance < 0) newBalance = 0;

      final status =
          _computePaymentStatus(newPaid: newPaid, newBalance: newBalance);
      if (!_validPaymentStatus.contains(status)) {
        throw Exception('Failed to compute payment status.');
      }

      final payment = PaymentRecord(
        id: paymentRef.id,
        amount: amount,
        method: m,
        paidAt: now,
        recordedByUid: uid,
        note: note,
      );

      tx.set(paymentRef, payment.toMap());
      tx.update(orderRef, <String, Object?>{
        'paidAmount': newPaid,
        'balance': newBalance,
        'paymentStatus': status,
        'updatedAt': now,
      });
    });
  }

  double _readNumber(Map<String, dynamic> data, String key) {
    final v = data[key];
    if (v is num) return v.toDouble();
    throw Exception('Order field "$key" is missing or invalid.');
  }

  String _computePaymentStatus({
    required double newPaid,
    required double newBalance,
  }) {
    if (newPaid <= 0) return 'unpaid';
    if (newBalance > 0.0001) return 'partial';
    return 'paid';
  }
}

