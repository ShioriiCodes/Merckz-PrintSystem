/// Audit log entry. Top-level collection auditLogs. Additive only.
/// TODO: Move to Cloud Functions for tamper-proof logs in production.
class AuditLogModel {
  const AuditLogModel({
    required this.id,
    required this.action,
    required this.entityType,
    required this.orderId,
    this.paymentId,
    required this.branchId,
    required this.actorUid,
    required this.actorRole,
    required this.message,
    this.before,
    this.after,
    required this.createdAt,
  });

  final String id;
  final String action;
  final String entityType;
  final String orderId;
  final String? paymentId;
  final String branchId;
  final String actorUid;
  final String actorRole;
  final String message;
  final Map<String, dynamic>? before;
  final Map<String, dynamic>? after;
  final DateTime createdAt;

  AuditLogModel copyWith({
    String? id,
    String? action,
    String? entityType,
    String? orderId,
    String? paymentId,
    String? branchId,
    String? actorUid,
    String? actorRole,
    String? message,
    Map<String, dynamic>? before,
    Map<String, dynamic>? after,
    DateTime? createdAt,
  }) {
    return AuditLogModel(
      id: id ?? this.id,
      action: action ?? this.action,
      entityType: entityType ?? this.entityType,
      orderId: orderId ?? this.orderId,
      paymentId: paymentId ?? this.paymentId,
      branchId: branchId ?? this.branchId,
      actorUid: actorUid ?? this.actorUid,
      actorRole: actorRole ?? this.actorRole,
      message: message ?? this.message,
      before: before ?? this.before,
      after: after ?? this.after,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'action': action,
      'entityType': entityType,
      'orderId': orderId,
      if (paymentId != null && paymentId!.isNotEmpty) 'paymentId': paymentId,
      'branchId': branchId,
      'actorUid': actorUid,
      'actorRole': actorRole,
      'message': message,
      if (before != null && before!.isNotEmpty) 'before': before,
      if (after != null && after!.isNotEmpty) 'after': after,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  /// fromMap with optional Firestore Timestamp for createdAt.
  static AuditLogModel fromMap(Map<String, dynamic> map, {String? id}) {
    final createdAt = _parseTimestamp(map['createdAt']);
    return AuditLogModel(
      id: id ?? map['id'] as String? ?? '',
      action: map['action'] as String,
      entityType: map['entityType'] as String,
      orderId: map['orderId'] as String,
      paymentId: map['paymentId'] as String?,
      branchId: map['branchId'] as String,
      actorUid: map['actorUid'] as String,
      actorRole: map['actorRole'] as String,
      message: map['message'] as String,
      before: map['before'] != null
          ? Map<String, dynamic>.from(map['before'] as Map)
          : null,
      after: map['after'] != null
          ? Map<String, dynamic>.from(map['after'] as Map)
          : null,
      createdAt: createdAt,
    );
  }

  static DateTime _parseTimestamp(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    // Firestore Timestamp has seconds and nanoseconds
    if (v is Map && (v['seconds'] != null || v['_seconds'] != null)) {
      final sec = v['seconds'] ?? v['_seconds'] as int? ?? 0;
      return DateTime.fromMillisecondsSinceEpoch(sec * 1000);
    }
    return DateTime.now();
  }
}
