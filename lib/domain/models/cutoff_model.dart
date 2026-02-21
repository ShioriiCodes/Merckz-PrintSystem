/// Daily cutoff snapshot. One per branch per date (YYYY-MM-DD).
/// TODO: Later move "close day" to Cloud Function for tamper-proof validation.
class CutoffModel {
  const CutoffModel({
    required this.id,
    required this.branchId,
    required this.date,
    required this.createdAt,
    required this.createdByUid,
    required this.totals,
    this.note,
  });

  final String id;
  final String branchId;
  final String date;
  final DateTime createdAt;
  final String createdByUid;
  final CutoffTotals totals;
  final String? note;

  CutoffModel copyWith({
    String? id,
    String? branchId,
    String? date,
    DateTime? createdAt,
    String? createdByUid,
    CutoffTotals? totals,
    String? note,
  }) {
    return CutoffModel(
      id: id ?? this.id,
      branchId: branchId ?? this.branchId,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      createdByUid: createdByUid ?? this.createdByUid,
      totals: totals ?? this.totals,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'branchId': branchId,
      'date': date,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'createdByUid': createdByUid,
      'totals': totals.toMap(),
      if (note != null && note!.isNotEmpty) 'note': note,
    };
  }

  static CutoffModel fromMap(Map<String, dynamic> map, {String? id}) {
    final totalsMap = map['totals'];
    return CutoffModel(
      id: id ?? map['id'] as String? ?? '',
      branchId: map['branchId'] as String,
      date: map['date'] as String,
      createdAt: _parseTimestamp(map['createdAt']),
      createdByUid: map['createdByUid'] as String,
      totals: totalsMap != null
          ? CutoffTotals.fromMap(Map<String, dynamic>.from(totalsMap as Map))
          : CutoffTotals.zero(),
      note: map['note'] as String?,
    );
  }

  static DateTime _parseTimestamp(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    if (v is Map && (v['seconds'] != null || v['_seconds'] != null)) {
      final sec = v['seconds'] ?? v['_seconds'] as int? ?? 0;
      return DateTime.fromMillisecondsSinceEpoch(sec * 1000);
    }
    return DateTime.now();
  }
}

class CutoffTotals {
  const CutoffTotals({
    required this.salesTotal,
    required this.ordersCount,
    required this.cancelledCount,
    required this.collectedTotal,
    required this.outstandingBalanceSnapshot,
    required this.byMethod,
  });

  final double salesTotal;
  final int ordersCount;
  final int cancelledCount;
  final double collectedTotal;
  final double outstandingBalanceSnapshot;
  final Map<String, double> byMethod;

  Map<String, dynamic> toMap() {
    return {
      'salesTotal': salesTotal,
      'ordersCount': ordersCount,
      'cancelledCount': cancelledCount,
      'collectedTotal': collectedTotal,
      'outstandingBalanceSnapshot': outstandingBalanceSnapshot,
      'byMethod': byMethod,
    };
  }

  static CutoffTotals fromMap(Map<String, dynamic> map) {
    final byMethodRaw = map['byMethod'];
    Map<String, double> byMethod = {};
    if (byMethodRaw is Map) {
      for (final e in (byMethodRaw as Map<String, dynamic>).entries) {
        byMethod[e.key.toString()] = (e.value as num).toDouble();
      }
    }
    return CutoffTotals(
      salesTotal: (map['salesTotal'] as num?)?.toDouble() ?? 0,
      ordersCount: (map['ordersCount'] as int?) ?? 0,
      cancelledCount: (map['cancelledCount'] as int?) ?? 0,
      collectedTotal: (map['collectedTotal'] as num?)?.toDouble() ?? 0,
      outstandingBalanceSnapshot:
          (map['outstandingBalanceSnapshot'] as num?)?.toDouble() ?? 0,
      byMethod: byMethod,
    );
  }

  static CutoffTotals zero() {
    return const CutoffTotals(
      salesTotal: 0,
      ordersCount: 0,
      cancelledCount: 0,
      collectedTotal: 0,
      outstandingBalanceSnapshot: 0,
      byMethod: {},
    );
  }
}
