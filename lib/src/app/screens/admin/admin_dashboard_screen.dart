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

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _branchesRepo = BranchesRepository();
  final _dashboardRepo = DashboardRepository();
  final _ordersRepo = OrdersRepository();

  List<BranchDoc> _branches = const [];
  String? _branchId; // null = all
  int _days = 30;

  late Future<_DashboardData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  DateTimeRange _rangeForDays(int days) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: days - 1));
    final end = now;
    return DateTimeRange(start: start, end: end);
  }

  Future<_DashboardData> _load() async {
    final branches = await _branchesRepo.listBranches();
    final range = _rangeForDays(_days);
    final stats = await _dashboardRepo.fetchStats(
      range: range,
      branchId: _branchId,
      sumLimit: 500,
    );
    final recent = await _ordersRepo.fetchRecentOrders(
      branchId: _branchId,
      limit: 10,
    );

    return _DashboardData(
      branches: branches,
      range: range,
      stats: stats,
      recentOrders: recent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        setState(() => _future = _load());
        await _future;
      },
      child: FutureBuilder<_DashboardData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            );
          }
          if (snap.hasError) {
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.x4),
              children: const [
                EmptyState(
                  icon: Icons.error_outline,
                  title: 'Failed to load dashboard',
                  message: 'Please pull to refresh and try again.',
                ),
              ],
            );
          }

          final data = snap.data!;
          _branches = data.branches;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.x4),
            children: [
              _FiltersCard(
                branches: _branches,
                branchId: _branchId,
                days: _days,
                range: data.range,
                onBranchChanged: (v) {
                  setState(() {
                    _branchId = v;
                    _future = _load();
                  });
                },
                onDaysChanged: (v) {
                  setState(() {
                    _days = v;
                    _future = _load();
                  });
                },
              ),
              const SizedBox(height: AppSpacing.x4),
              _KpisSection(
                stats: data.stats,
                rangeLabel:
                    '${Formatters.date(data.range.start)} — ${Formatters.date(data.range.end)}',
              ),
              const SizedBox(height: AppSpacing.x4),
              SectionCard(
                title: 'Recent Orders',
                trailing: Text(
                  'Latest 10',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                child: data.recentOrders.isEmpty
                    ? const EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'No recent orders',
                        message:
                            'Orders will show here as soon as they are created.',
                      )
                    : Column(
                        children: [
                          for (final o in data.recentOrders) ...[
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
    );
  }
}

class _FiltersCard extends StatelessWidget {
  const _FiltersCard({
    required this.branches,
    required this.branchId,
    required this.days,
    required this.range,
    required this.onBranchChanged,
    required this.onDaysChanged,
  });

  final List<BranchDoc> branches;
  final String? branchId;
  final int days;
  final DateTimeRange range;
  final ValueChanged<String?> onBranchChanged;
  final ValueChanged<int> onDaysChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SectionCard(
      title: 'Filters',
      trailing: Text(
        '${Formatters.date(range.start)} — ${Formatters.date(range.end)}',
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: cs.onSurfaceVariant),
      ),
      child: Column(
        children: [
          DropdownButtonFormField<String?>(
            key: ValueKey(branchId),
            initialValue: branchId,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Branch',
              helperText: 'All branches by default.',
            ),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('All branches'),
              ),
              for (final b in branches)
                DropdownMenuItem<String?>(
                  value: b.id,
                  child: Text(b.displayName),
                ),
            ],
            onChanged: onBranchChanged,
          ),
          const SizedBox(height: AppSpacing.x3),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Date range',
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: AppSpacing.x2),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _RangeChip(
                label: 'Last 7 days',
                selected: days == 7,
                onTap: () => onDaysChanged(7),
              ),
              _RangeChip(
                label: 'Last 30 days',
                selected: days == 30,
                onTap: () => onDaysChanged(30),
              ),
              _RangeChip(
                label: 'Last 90 days',
                selected: days == 90,
                onTap: () => onDaysChanged(90),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _KpisSection extends StatelessWidget {
  const _KpisSection({
    required this.stats,
    required this.rangeLabel,
  });

  final DashboardStats stats;
  final String rangeLabel;

  @override
  Widget build(BuildContext context) {
    final moneySubtitle = 'Range-based totals (last range, capped reads)';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'KPIs',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.x2),
        LayoutBuilder(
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
                KpiCard(
                  title: 'Total Orders',
                  value: '${stats.totalOrders}',
                  subtitle: rangeLabel,
                  icon: Icons.receipt_long_rounded,
                ),
                KpiCard(
                  title: 'New',
                  value: '${stats.newOrders}',
                  icon: Icons.fiber_new_rounded,
                ),
                KpiCard(
                  title: 'Printing',
                  value: '${stats.printingOrders}',
                  icon: Icons.print_rounded,
                ),
                KpiCard(
                  title: 'Ready',
                  value: '${stats.readyOrders}',
                  icon: Icons.check_circle_outline_rounded,
                ),
                KpiCard(
                  title: 'Released',
                  value: '${stats.releasedOrders}',
                  icon: Icons.local_shipping_outlined,
                ),
                KpiCard(
                  title: 'Cancelled',
                  value: '${stats.cancelledOrders}',
                  icon: Icons.cancel_outlined,
                ),
                KpiCard(
                  title: 'Unpaid',
                  value: '${stats.unpaidCount}',
                  icon: Icons.money_off_rounded,
                ),
                KpiCard(
                  title: 'Partial',
                  value: '${stats.partialCount}',
                  icon: Icons.payments_outlined,
                ),
                KpiCard(
                  title: 'Paid',
                  value: '${stats.paidCount}',
                  icon: Icons.verified_rounded,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.x3),
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final cols = w >= 980 ? 3 : 1;
            return GridView.count(
              crossAxisCount: cols,
              crossAxisSpacing: AppSpacing.x3,
              mainAxisSpacing: AppSpacing.x3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: cols == 1 ? 3.0 : 2.2,
              children: [
                KpiCard(
                  title: 'Total Sales',
                  value: Formatters.php(stats.totalSales),
                  subtitle: moneySubtitle,
                  icon: Icons.trending_up_rounded,
                ),
                KpiCard(
                  title: 'Total Paid',
                  value: Formatters.php(stats.totalPaid),
                  subtitle: moneySubtitle,
                  icon: Icons.account_balance_wallet_outlined,
                ),
                KpiCard(
                  title: 'Total Balance',
                  value: Formatters.php(stats.totalBalance),
                  subtitle: moneySubtitle,
                  icon: Icons.payments_outlined,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _DashboardData {
  const _DashboardData({
    required this.branches,
    required this.range,
    required this.stats,
    required this.recentOrders,
  });

  final List<BranchDoc> branches;
  final DateTimeRange range;
  final DashboardStats stats;
  final List<OrderDoc> recentOrders;
}

