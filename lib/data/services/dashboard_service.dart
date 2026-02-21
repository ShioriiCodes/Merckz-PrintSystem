import '../../core/utils/date_utils.dart';
import '../../domain/models/order_model.dart';
import '../../domain/models/dashboard_summary.dart';

/// Computes dashboard KPIs from orders.
/// TODO: Firestore — replace with server queries (today date range, pending status filter) for real-time data.
class DashboardService {
  /// Today = same local date as [now]. Excludes cancelled from sales/balance.
  DashboardSummary computeTodaySummary(List<OrderModel> orders, DateTime now) {
    final todayStart = AppDateUtils.startOfDay(now);
    final todayEnd = AppDateUtils.endOfDay(now);

    double todaySales = 0;
    int todayOrders = 0;
    double outstandingBalance = 0;
    int newCount = 0;
    int printingCount = 0;
    int readyCount = 0;

    for (final o in orders) {
      final isCancelled = o.status == OrderStatus.cancelled;
      final createdToday = !o.createdAt.isBefore(todayStart) &&
          o.createdAt.isBefore(todayEnd);

      if (createdToday && !isCancelled) {
        todaySales += o.totalAmount;
        todayOrders += 1;
      }
      if (!isCancelled && o.balance > 0) {
        outstandingBalance += o.balance;
      }
      switch (o.status) {
        case OrderStatus.newOrder:
          newCount++;
          break;
        case OrderStatus.printing:
          printingCount++;
          break;
        case OrderStatus.ready:
          readyCount++;
          break;
        default:
          break;
      }
    }

    final pendingJobs = newCount + printingCount + readyCount;

    return DashboardSummary(
      todaySales: todaySales,
      todayOrders: todayOrders,
      pendingJobs: pendingJobs,
      outstandingBalance: outstandingBalance,
      newCount: newCount,
      printingCount: printingCount,
      readyCount: readyCount,
    );
  }
}
