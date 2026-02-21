import '../../core/utils/session.dart';
import '../../domain/models/order_model.dart';
import '../../domain/models/payment_model.dart';
import '../../domain/models/audit_log_model.dart';
import '../repositories/audit_logs_repository.dart';

/// Business formatting for audit logs. Client-side creation for MVP.
/// TODO: Move to Cloud Functions for tamper-proof logs in production.
class AuditLogsService {
  AuditLogsService(this._repo);

  final AuditLogsRepository _repo;

  Future<void> logOrderCreated(OrderModel order) async {
    final log = AuditLogModel(
      id: '',
      action: 'order_created',
      entityType: 'order',
      orderId: order.id,
      paymentId: null,
      branchId: order.branchId,
      actorUid: Session.uid,
      actorRole: Session.actorRole,
      message: 'Order created by ${Session.actorRole}',
      before: null,
      after: _orderSnapshot(order),
      createdAt: DateTime.now(),
    );
    await _repo.createLog(log);
  }

  Future<void> logOrderUpdated({
    required OrderModel before,
    required OrderModel after,
  }) async {
    final log = AuditLogModel(
      id: '',
      action: 'order_updated',
      entityType: 'order',
      orderId: after.id,
      paymentId: null,
      branchId: after.branchId,
      actorUid: Session.uid,
      actorRole: Session.actorRole,
      message: 'Order updated by ${Session.actorRole}',
      before: _orderSnapshot(before),
      after: _orderSnapshot(after),
      createdAt: DateTime.now(),
    );
    await _repo.createLog(log);
  }

  Future<void> logOrderStatusChanged({
    required String orderId,
    required String beforeStatus,
    required String afterStatus,
    required String branchId,
  }) async {
    final log = AuditLogModel(
      id: '',
      action: 'order_status_changed',
      entityType: 'order',
      orderId: orderId,
      paymentId: null,
      branchId: branchId,
      actorUid: Session.uid,
      actorRole: Session.actorRole,
      message: 'Status changed: $beforeStatus → $afterStatus',
      before: {'status': beforeStatus},
      after: {'status': afterStatus},
      createdAt: DateTime.now(),
    );
    await _repo.createLog(log);
  }

  Future<void> logPaymentCreated({
    required String orderId,
    required PaymentModel payment,
    required String branchId,
  }) async {
    final amountStr = payment.amount is double
        ? '₱${(payment.amount as double).toStringAsFixed(2)}'
        : '₱$payment.amount';
    final methodStr = PaymentModel.methodLabel(payment.method);
    final log = AuditLogModel(
      id: '',
      action: 'payment_created',
      entityType: 'payment',
      orderId: orderId,
      paymentId: payment.id.isNotEmpty ? payment.id : null,
      branchId: branchId,
      actorUid: Session.uid,
      actorRole: Session.actorRole,
      message: 'Payment recorded: $amountStr via $methodStr',
      before: null,
      after: {
        'amount': payment.amount,
        'method': payment.method.name,
      },
      createdAt: DateTime.now(),
    );
    await _repo.createLog(log);
  }

  Stream<List<AuditLogModel>> watchLogsForOrder({
    required String orderId,
    required String branchId,
  }) {
    return _repo.watchLogsForOrder(orderId: orderId, branchId: branchId);
  }

  static Map<String, dynamic> _orderSnapshot(OrderModel o) {
    return {
      'status': o.status.name,
      'paymentStatus': o.paymentStatus.name,
      'totalAmount': o.totalAmount,
      'paidAmount': o.paidAmount,
      'balance': o.balance,
      if (o.dueDate != null) 'dueDate': o.dueDate!.toIso8601String(),
      'customerName': o.customerName,
      'productType': o.productType,
      if (o.quantity != null) 'quantity': o.quantity,
      if (o.contact != null) 'contact': o.contact,
    };
  }
}
