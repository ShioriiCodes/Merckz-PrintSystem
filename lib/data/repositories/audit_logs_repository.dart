import '../../domain/models/audit_log_model.dart';

/// Abstract audit logs repository. Create-only from app; read for Activity timeline.
abstract class AuditLogsRepository {
  Future<void> createLog(AuditLogModel log);

  Stream<List<AuditLogModel>> watchLogsForOrder({
    required String orderId,
    required String branchId,
  });
}
