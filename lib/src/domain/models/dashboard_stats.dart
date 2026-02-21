class DashboardStats {
  const DashboardStats({
    required this.totalOrders,
    required this.newOrders,
    required this.printingOrders,
    required this.readyOrders,
    required this.releasedOrders,
    required this.cancelledOrders,
    required this.unpaidCount,
    required this.partialCount,
    required this.paidCount,
    required this.totalSales,
    required this.totalPaid,
    required this.totalBalance,
  });

  final int totalOrders;
  final int newOrders;
  final int printingOrders;
  final int readyOrders;
  final int releasedOrders;
  final int cancelledOrders;

  final int unpaidCount;
  final int partialCount;
  final int paidCount;

  final double totalSales;
  final double totalPaid;
  final double totalBalance;

  static DashboardStats empty() {
    return const DashboardStats(
      totalOrders: 0,
      newOrders: 0,
      printingOrders: 0,
      readyOrders: 0,
      releasedOrders: 0,
      cancelledOrders: 0,
      unpaidCount: 0,
      partialCount: 0,
      paidCount: 0,
      totalSales: 0,
      totalPaid: 0,
      totalBalance: 0,
    );
  }
}

