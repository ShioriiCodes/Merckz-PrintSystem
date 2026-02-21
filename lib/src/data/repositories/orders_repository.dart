import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderDoc {
  const OrderDoc({
    required this.id,
    required this.ref,
    required this.data,
  });

  final String id;
  final DocumentReference<Map<String, dynamic>> ref;
  final Map<String, dynamic> data;

  String get branchId => (data['branchId'] as String?) ?? '';
  String get createdByUid => (data['createdByUid'] as String?) ?? '';
  String get customerName => (data['customerName'] as String?) ?? '';
  String get contact => (data['contact'] as String?) ?? '';
  String get productType => (data['productType'] as String?) ?? '';

  double get totalAmount => _readNum(data['totalAmount']);
  double get paidAmount => _readNum(data['paidAmount']);
  double get balance => _readNum(data['balance']);

  String get paymentStatus => ((data['paymentStatus'] as String?) ?? '').trim();
  String get status => ((data['status'] as String?) ?? '').trim();

  Timestamp? get createdAt {
    final v = data['createdAt'];
    return v is Timestamp ? v : null;
  }

  Timestamp? get updatedAt {
    final v = data['updatedAt'];
    return v is Timestamp ? v : null;
  }

  Timestamp? get dueDate {
    final v = data['dueDate'];
    return v is Timestamp ? v : null;
  }

  static double _readNum(Object? v) {
    if (v is num) return v.toDouble();
    return 0;
  }

  factory OrderDoc.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snap,
  ) {
    return OrderDoc(
      id: snap.id,
      ref: snap.reference,
      data: snap.data() ?? const <String, dynamic>{},
    );
  }
}

class OrdersPage {
  const OrdersPage({
    required this.orders,
    required this.lastDoc,
    required this.hasMore,
  });

  final List<OrderDoc> orders;
  final DocumentSnapshot<Map<String, dynamic>>? lastDoc;
  final bool hasMore;
}

class OrdersFilters {
  const OrdersFilters({
    this.branchId,
    this.status,
    this.paymentStatus,
    this.range,
  });

  final String? branchId; // null = all
  final String? status; // null = all; Firestore raw: new|printing|ready|released|cancelled
  final String? paymentStatus; // null = all; unpaid|partial|paid
  final DateTimeRange? range; // createdAt range filter
}

class OrdersRepository {
  OrdersRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _firestore.collection('orders');

  Query<Map<String, dynamic>> _applyFilters(
    Query<Map<String, dynamic>> q,
    OrdersFilters filters,
  ) {
    final branchId = filters.branchId?.trim();
    if (branchId != null && branchId.isNotEmpty) {
      q = q.where('branchId', isEqualTo: branchId);
    }
    final status = filters.status?.trim();
    if (status != null && status.isNotEmpty) {
      q = q.where('status', isEqualTo: status);
    }
    final payment = filters.paymentStatus?.trim();
    if (payment != null && payment.isNotEmpty) {
      q = q.where('paymentStatus', isEqualTo: payment);
    }
    final range = filters.range;
    if (range != null) {
      final start = Timestamp.fromDate(range.start);
      final end = Timestamp.fromDate(range.end);
      q = q
          .where('createdAt', isGreaterThanOrEqualTo: start)
          .where('createdAt', isLessThanOrEqualTo: end);
    }
    return q;
  }

  Future<OrdersPage> fetchOrdersPage({
    required OrdersFilters filters,
    required int pageSize,
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
  }) async {
    Query<Map<String, dynamic>> q = _orders;
    q = _applyFilters(q, filters);
    q = q.orderBy('createdAt', descending: true).limit(pageSize);
    if (startAfter != null) {
      q = q.startAfterDocument(startAfter);
    }
    final snap = await q.get();
    final orders = snap.docs.map(OrderDoc.fromSnapshot).toList();
    final lastDoc = snap.docs.isEmpty ? null : snap.docs.last;
    final hasMore = snap.docs.length == pageSize;
    return OrdersPage(orders: orders, lastDoc: lastDoc, hasMore: hasMore);
  }

  Future<List<OrderDoc>> fetchRecentOrders({
    String? branchId,
    int limit = 10,
  }) async {
    Query<Map<String, dynamic>> q = _orders.orderBy('createdAt', descending: true);
    final b = branchId?.trim();
    if (b != null && b.isNotEmpty) {
      q = q.where('branchId', isEqualTo: b);
    }
    final snap = await q.limit(limit).get();
    return snap.docs.map(OrderDoc.fromSnapshot).toList();
  }

  Stream<OrderDoc?> watchOrder(String orderId) {
    return _orders.doc(orderId).snapshots().map((snap) {
      if (!snap.exists) return null;
      return OrderDoc.fromSnapshot(snap);
    });
  }

  Future<OrderDoc?> getOrder(String orderId) async {
    final snap = await _orders.doc(orderId).get();
    if (!snap.exists) return null;
    return OrderDoc.fromSnapshot(snap);
  }

  Query<Map<String, dynamic>> paymentsQuery(String orderId) {
    return _orders.doc(orderId).collection('payments');
  }
}

/*
Required composite indexes (Firestore console will prompt “Create index”):
- orders: (branchId ASC, createdAt DESC)
- orders: (status ASC, createdAt DESC)
- orders: (paymentStatus ASC, createdAt DESC)
- orders: (branchId ASC, status ASC, createdAt DESC)
- orders: (branchId ASC, paymentStatus ASC, createdAt DESC)
- orders: (branchId ASC, status ASC, paymentStatus ASC, createdAt DESC)  // if you combine all filters
*/

