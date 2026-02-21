import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../domain/models/dashboard_stats.dart';

class DashboardRepository {
  DashboardRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Fetch dashboard stats within a date range.
  ///
  /// - If [branchId] is provided: branch dashboard
  /// - If [branchId] is null: admin "all branches" dashboard (combined)
  ///
  /// Counts use Firestore `count()` aggregations (index-only).
  /// Sums use a bounded query (reads docs in the range) for MVP safety.
  Future<DashboardStats> fetchStats({
    required DateTimeRange range,
    String? branchId,
    bool salesReleasedOnly = true,
    int sumLimit = 500,
  }) async {
    final orders =
        _firestore.collection('orders').withConverter<Map<String, dynamic>>(
              fromFirestore: (snap, _) => snap.data() ?? <String, dynamic>{},
              toFirestore: (value, _) => value,
            );

    final start = Timestamp.fromDate(range.start);
    final end = Timestamp.fromDate(range.end);

    Query<Map<String, dynamic>> base = orders
        .where('createdAt', isGreaterThanOrEqualTo: start)
        .where('createdAt', isLessThanOrEqualTo: end);

    if (branchId != null && branchId.trim().isNotEmpty) {
      base = base.where('branchId', isEqualTo: branchId.trim());
    }

    Future<int> countWhere(String field, String value) async {
      final snap = await base.where(field, isEqualTo: value).count().get();
      return snap.count ?? 0;
    }

    final counts = await Future.wait<int>([
      base.count().get().then((s) => s.count ?? 0),
      countWhere('status', 'new'),
      countWhere('status', 'printing'),
      countWhere('status', 'ready'),
      countWhere('status', 'released'),
      countWhere('status', 'cancelled'),
      countWhere('paymentStatus', 'unpaid'),
      countWhere('paymentStatus', 'partial'),
      countWhere('paymentStatus', 'paid'),
    ]);

    final totalOrders = counts[0];
    final newOrders = counts[1];
    final printingOrders = counts[2];
    final readyOrders = counts[3];
    final releasedOrders = counts[4];
    final cancelledOrders = counts[5];
    final unpaidCount = counts[6];
    final partialCount = counts[7];
    final paidCount = counts[8];

    final sumSnap = await base
        .orderBy('createdAt', descending: true)
        .limit(sumLimit)
        .get();
    double totalSales = 0;
    double totalPaid = 0;
    double totalBalance = 0;

    for (final doc in sumSnap.docs) {
      final data = doc.data();
      final rawStatus = (data['status'] as String?) ?? '';
      if (!salesReleasedOnly || rawStatus.trim().toLowerCase() == 'released') {
        totalSales += _readNum(data, 'totalAmount');
      }
      totalPaid += _readNum(data, 'paidAmount');
      totalBalance += _readNum(data, 'balance');
    }

    if (totalSales < 0) totalSales = 0;
    if (totalPaid < 0) totalPaid = 0;
    if (totalBalance < 0) totalBalance = 0;

    return DashboardStats(
      totalOrders: totalOrders,
      newOrders: newOrders,
      printingOrders: printingOrders,
      readyOrders: readyOrders,
      releasedOrders: releasedOrders,
      cancelledOrders: cancelledOrders,
      unpaidCount: unpaidCount,
      partialCount: partialCount,
      paidCount: paidCount,
      totalSales: double.parse(totalSales.toStringAsFixed(2)),
      totalPaid: double.parse(totalPaid.toStringAsFixed(2)),
      totalBalance: double.parse(totalBalance.toStringAsFixed(2)),
    );
  }

  double _readNum(Map<String, dynamic> data, String key) {
    final v = data[key];
    if (v is num) return v.toDouble();
    return 0;
  }
}

/*
Required composite indexes (Firestore console will prompt “Create index”):
- orders: (createdAt ASC) + filters on branchId/status/paymentStatus as used in fetchStats
- orders: (branchId ASC, createdAt ASC)
- orders: (status ASC, createdAt ASC)
- orders: (paymentStatus ASC, createdAt ASC)
- orders: (branchId ASC, status ASC, createdAt ASC)
- orders: (branchId ASC, paymentStatus ASC, createdAt ASC)
*/

