import '../repositories/audit_logs_repository.dart';
import '../repositories/cutoffs_repository.dart';
import '../repositories/mock_audit_logs_repository.dart';
import '../repositories/mock_cutoffs_repository.dart';
import '../repositories/mock_orders_repository.dart';
import '../repositories/mock_payments_repository.dart';
import '../repositories/payments_repository.dart';
import 'audit_logs_service.dart';
import 'cutoff_service.dart';
import 'dashboard_service.dart';
import 'orders_service.dart';
import 'payments_service.dart';

/// Shared mock orders repo so payment updates apply to the same in-memory orders.
final MockOrdersRepository _mockOrdersRepo = MockOrdersRepository();

final OrdersService ordersService = OrdersService(_mockOrdersRepo);

final PaymentsRepository paymentsRepository =
    MockPaymentsRepository(_mockOrdersRepo);

final PaymentsService paymentsService = PaymentsService(paymentsRepository);

final DashboardService dashboardService = DashboardService();

/// Audit logs: mock by default. Swap to FirestoreAuditLogsRepository when Firebase is initialized.
final AuditLogsRepository auditLogsRepository = MockAuditLogsRepository();
final AuditLogsService auditLogsService = AuditLogsService(auditLogsRepository);

/// Cutoffs: mock by default. Swap to FirestoreCutoffsRepository when Firebase is initialized.
final CutoffsRepository cutoffsRepository = MockCutoffsRepository();
final CutoffService cutoffService = CutoffService(
  _mockOrdersRepo,
  paymentsRepository,
  cutoffsRepository,
);
