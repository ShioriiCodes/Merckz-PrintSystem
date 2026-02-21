/// Summary for branch dashboard (Phase 3).
/// TODO: Firestore — populate from today-range and pending-status queries instead of in-memory compute.
class DashboardSummary {
  const DashboardSummary({
    required this.todaySales,
    required this.todayOrders,
    required this.pendingJobs,
    required this.outstandingBalance,
    required this.newCount,
    required this.printingCount,
    required this.readyCount,
  });

  final double todaySales;
  final int todayOrders;
  final int pendingJobs;
  final double outstandingBalance;
  final int newCount;
  final int printingCount;
  final int readyCount;
}
