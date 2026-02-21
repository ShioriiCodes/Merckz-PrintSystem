import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/audit_log_model.dart';
import 'audit_logs_repository.dart';

/// Firestore implementation for auditLogs collection. Uses serverTimestamp for createdAt when possible.
/// TODO: Move to Cloud Functions for tamper-proof logs in production.
class FirestoreAuditLogsRepository implements AuditLogsRepository {
  FirestoreAuditLogsRepository([FirebaseFirestore? firestore])
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const String _collection = 'auditLogs';

  @override
  Future<void> createLog(AuditLogModel log) async {
    try {
      final data = log.toMap();
      data['createdAt'] = FieldValue.serverTimestamp();
      await _firestore.collection(_collection).add(data);
    } catch (e, st) {
      // Avoid crashing app if Firestore not initialized or permission denied
      assert(() {
        // ignore: avoid_print
        print('AuditLogs createLog failed: $e\n$st');
        return true;
      }());
      rethrow;
    }
  }

  @override
  Stream<List<AuditLogModel>> watchLogsForOrder({
    required String orderId,
    required String branchId,
  }) async* {
    try {
      await for (final snapshot in _firestore
          .collection(_collection)
          .where('orderId', isEqualTo: orderId)
          .where('branchId', isEqualTo: branchId)
          .orderBy('createdAt', descending: true)
          .snapshots()) {
        final list = snapshot.docs.map((d) {
          final map = Map<String, dynamic>.from(d.data());
          map['id'] = d.id;
          final createdAt = map['createdAt'];
          if (createdAt is Timestamp) map['createdAt'] = createdAt.toDate().toIso8601String();
          return AuditLogModel.fromMap(map, id: d.id);
        }).toList();
        yield list;
      }
    } on FirebaseException catch (e) {
      if (e.code == 'failed-precondition' || e.message?.contains('index') == true) {
        // Composite index required. Log and yield empty; show message in UI.
        assert(() {
          // ignore: avoid_print
          print('AuditLogs watchLogsForOrder index required: ${e.message}');
          return true;
        }());
        yield [];
      } else {
        rethrow;
      }
    } catch (e, st) {
      assert(() {
        // ignore: avoid_print
        print('AuditLogs watchLogsForOrder failed: $e\n$st');
        return true;
      }());
      yield [];
    }
  }
}
