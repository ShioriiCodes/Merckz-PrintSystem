import 'package:flutter/material.dart';

import '../../../app/widgets/empty_state.dart';
import '../../../app/widgets/section_card.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/repositories/branches_repository.dart';
import '../../../data/repositories/dashboard_repository.dart';
import '../../../data/repositories/orders_repository.dart';
import '../../../domain/models/dashboard_stats.dart';
import 'order_details_screen.dart';
import 'widgets/kpi_card.dart';
import 'widgets/order_tile.dart';

class BranchDetailsScreen extends StatefulWidget {
  const BranchDetailsScreen({super.key, required this.branchId});
  final String branchId;

  @override
  State<BranchDetailsScreen> createState() => _BranchDetailsScreenState();
}

class _BranchDetailsScreenState extends State<BranchDetailsScreen> {
  final _branchesRepo = BranchesRepository();
  final _dashboardRepo = DashboardRepository();
  final _ordersRepo = OrdersRepository();

  int _days = 30;
  late Future<_BranchDetailsData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  DateTimeRange _rangeForDays(int days) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: days - 1));
    return DateTimeRange(start: start, end: now);
  }

  Future<_BranchDetailsData> _load() async {
    final branch = await _branchesRepo.getBranch(widget.branchId);
    final range = _rangeForDays(_days);
    final stats = await _dashboardRepo.fetchStats(
      range: range,
      branchId: widget.branchId,
      sumLimit: 500,
    );
    final recent =
        await _ordersRepo.fetchRecentOrders(branchId: widget.branchId, limit: 10);
    return _BranchDetailsData(branch: branch, range: range, stats: stats, recent: recent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Branch Details')),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _future = _load());
          await _future;
        },
        child: FutureBuilder<_BranchDetailsData>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.x4),
                children: const [
                  EmptyState(
                    icon: Icons.error_outline,
                    title: 'Failed to load branch',
                    message: 'Please pull to refresh and try again.',
                  ),
                ],
              );
            }

            final data = snap.data!;
            final title = data.branch?.displayName ?? widget.branchId;

            return ListView(
              padding: const EdgeInsets.all(AppSpacing.x4),
              children: [
                SectionCard(
                  title: title,
                  trailing: Text(
                    '${Formatters.date(data.range.start)} — ${Formatters.date(data.range.end)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('Last 7 days'),
                        selected: _days == 7,
                        onSelected: (_) => setState(() {
                          _days = 7;
                          _future = _load();
                        }),
                      ),
                      FilterChip(
                        label: const Text('Last 30 days'),
                        selected: _days == 30,
                        onSelected: (_) => setState(() {
                          _days = 30;
                          _future = _load();
                        }),
                      ),
                      FilterChip(
                        label: const Text('Last 90 days'),
                        selected: _days == 90,
                        onSelected: (_) => setState(() {
                          _days = 90;
                          _future = _load();
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
                _BranchKpis(stats: data.stats),
                const SizedBox(height: AppSpacing.x4),
                SectionCard(
                  title: 'Recent orders',
                  trailing: const Text('Latest 10'),
                  child: data.recent.isEmpty
                      ? const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No orders',
                          message: 'No orders found for this branch yet.',
                        )
                      : Column(
                          children: [
                            for (final o in data.recent) ...[
                              AdminOrderTile(
                                order: o,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          AdminOrderDetailsScreen(orderId: o.id),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: AppSpacing.x2),
                            ],
                          ],
                        ),
                ),
                const SizedBox(height: AppSpacing.x6),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BranchKpis extends StatelessWidget {
  const _BranchKpis({required this.stats});
  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 980
            ? 4
            : w >= 720
                ? 3
                : 2;
        return GridView.count(
          crossAxisCount: cols,
          crossAxisSpacing: AppSpacing.x3,
          mainAxisSpacing: AppSpacing.x3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.45,
          children: [
            KpiCard(title: 'Total Orders', value: '${stats.totalOrders}', icon: Icons.receipt_long_rounded),
            KpiCard(title: 'New', value: '${stats.newOrders}', icon: Icons.fiber_new_rounded),
            KpiCard(title: 'Printing', value: '${stats.printingOrders}', icon: Icons.print_rounded),
            KpiCard(title: 'Ready', value: '${stats.readyOrders}', icon: Icons.check_circle_outline_rounded),
            KpiCard(title: 'Released', value: '${stats.releasedOrders}', icon: Icons.local_shipping_outlined),
            KpiCard(title: 'Cancelled', value: '${stats.cancelledOrders}', icon: Icons.cancel_outlined),
            KpiCard(title: 'Unpaid', value: '${stats.unpaidCount}', icon: Icons.money_off_rounded),
            KpiCard(title: 'Partial', value: '${stats.partialCount}', icon: Icons.payments_outlined),
            KpiCard(title: 'Paid', value: '${stats.paidCount}', icon: Icons.verified_rounded),
            KpiCard(title: 'Sales', value: Formatters.php(stats.totalSales), icon: Icons.trending_up_rounded),
            KpiCard(title: 'Paid', value: Formatters.php(stats.totalPaid), icon: Icons.account_balance_wallet_outlined),
            KpiCard(title: 'Balance', value: Formatters.php(stats.totalBalance), icon: Icons.payments_outlined),
          ],
        );
      },
    );
  }
}

class _BranchDetailsData {
  const _BranchDetailsData({
    required this.branch,
    required this.range,
    required this.stats,
    required this.recent,
  });

  final BranchDoc? branch;
  final DateTimeRange range;
  final DashboardStats stats;
  final List<OrderDoc> recent;
}

