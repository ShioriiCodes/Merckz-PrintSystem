import 'dart:async';
import '../../domain/models/audit_log_model.dart';
import 'audit_logs_repository.dart';

/// In-memory audit logs. For UI testing when Firestore is not wired.
class MockAuditLogsRepository implements AuditLogsRepository {
  final List<AuditLogModel> _logs = [];
  final Map<String, StreamController<List<AuditLogModel>>> _controllers = {};

  @override
  Future<void> createLog(AuditLogModel log) async {
    final id = log.id.isEmpty ? 'log-${DateTime.now().millisecondsSinceEpoch}' : log.id;
    _logs.insert(0, log.copyWith(id: id, createdAt: DateTime.now()));
    _notifyOrder(log.orderId, log.branchId);
  }

  void _notifyOrder(String orderId, String branchId) {
    final key = '${orderId}_$branchId';
    final c = _controllers[key];
    if (c != null && !c.isClosed) {
      c.add(_logs
          .where((l) => l.orderId == orderId && l.branchId == branchId)
          .toList());
    }
  }

  List<AuditLogModel> _listFor(String orderId, String branchId) {
    return _logs
        .where((l) => l.orderId == orderId && l.branchId == branchId)
        .toList();
  }

  @override
  Stream<List<AuditLogModel>> watchLogsForOrder({
    required String orderId,
    required String branchId,
  }) {
    final key = '${orderId}_$branchId';
    if (!_controllers.containsKey(key)) {
      _controllers[key] = StreamController<List<AuditLogModel>>.broadcast();
    }
    final c = _controllers[key]!;
    c.add(_listFor(orderId, branchId));
    return c.stream;
  }
}
