import '../../core/utils/date_utils.dart';
import '../../domain/models/order_model.dart';
import '../../domain/models/cutoff_model.dart';
import '../repositories/orders_repository.dart';
import '../repositories/payments_repository.dart';
import '../repositories/cutoffs_repository.dart';

/// Computes daily totals for cut-off. Sales from orders.createdAt; collected from payments.paidAt.
/// TODO: Optimize cashflow aggregation via Cloud Function / aggregation layer later.
class CutoffService {
  CutoffService(this._ordersRepo, this._paymentsRepo, this._cutoffsRepo);

  final OrdersRepository _ordersRepo;
  final PaymentsRepository _paymentsRepo;
  final CutoffsRepository _cutoffsRepo;

  Future<CutoffModel?> getCutoff({
    required String branchId,
    required String dateKey,
  }) =>
      _cutoffsRepo.getCutoff(branchId: branchId, dateKey: dateKey);

  /// Compute live totals for the given branch and day.
  Future<CutoffTotals> computeDailyTotals({
    required String branchId,
    required DateTime day,
  }) async {
    final startOfDay = AppDateUtils.startOfDay(day);
    final endOfDay = AppDateUtils.endOfDay(day);

    final allOrders = await _ordersRepo.listOrders();
    final branchOrders = allOrders.where((o) => o.branchId == branchId).toList();

    double salesTotal = 0;
    int ordersCount = 0;
    int cancelledCount = 0;
    for (final o in branchOrders) {
      final createdInDay = !o.createdAt.isBefore(startOfDay) &&
          o.createdAt.isBefore(endOfDay);
      if (!createdInDay) continue;
      ordersCount++;
      if (o.status == OrderStatus.cancelled) {
        cancelledCount++;
      } else {
        salesTotal += o.totalAmount;
      }
    }

    double outstandingBalanceSnapshot = 0;
    for (final o in branchOrders) {
      if (o.status != OrderStatus.cancelled && o.balance > 0) {
        outstandingBalanceSnapshot += o.balance;
      }
    }

    double collectedTotal = 0;
    final byMethod = <String, double>{'cash': 0, 'gcash': 0, 'bank': 0};
    for (final o in branchOrders) {
      final payments = await _paymentsRepo.listPayments(o.id);
      for (final p in payments) {
        if (p.paidAt.isBefore(startOfDay) || !p.paidAt.isBefore(endOfDay)) {
          continue;
        }
        final amount = p.amount.toDouble();
        collectedTotal += amount;
        final key = p.method.name;
        byMethod[key] = (byMethod[key] ?? 0) + amount;
      }
    }

    return CutoffTotals(
      salesTotal: salesTotal,
      ordersCount: ordersCount,
      cancelledCount: cancelledCount,
      collectedTotal: collectedTotal,
      outstandingBalanceSnapshot: outstandingBalanceSnapshot,
      byMethod: byMethod,
    );
  }

  /// Create cutoff for the day. Caller must ensure one per branch per date.
  Future<void> createCutoff(CutoffModel cutoff) async {
    await _cutoffsRepo.createCutoff(cutoff);
  }
}
