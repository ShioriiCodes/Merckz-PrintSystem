import 'package:flutter/material.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/permissions.dart';
import '../../../core/utils/session.dart';
import '../../../core/utils/ui_feedback.dart';
import '../../../data/services/orders_service_locator.dart';
import '../../../domain/models/dashboard_summary.dart';
import '../../../domain/models/order_model.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/money_text.dart';
import '../../widgets/role_guard.dart';
import '../orders/orders_list_screen.dart';
import '../orders/create_order_screen.dart';

/// Branch-level dashboard: today's sales, orders, pending jobs, outstanding balance, quick actions.
class BranchDashboardScreen extends StatefulWidget {
  const BranchDashboardScreen({super.key});

  @override
  State<BranchDashboardScreen> createState() => _BranchDashboardScreenState();
}

class _BranchDashboardScreenState extends State<BranchDashboardScreen> {
  bool _loading = true;
  DashboardSummary? _summary;
  List<OrderModel> _orders = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await ordersService.listOrders();
    final summary = dashboardService.computeTodaySummary(list, DateTime.now());
    if (mounted) {
      setState(() {
        _orders = list;
        _summary = summary;
        _loading = false;
      });
    }
  }

  void _openCreateOrder() async {
    if (!Permissions.canCreateOrder(Session.role)) {
      if (mounted) UiFeedback.showAppSnackBar(context, 'Not allowed', isError: true);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const CreateOrderScreen(),
      ),
    );
    _load();
  }

  void _openOrders({
    String? initialStatus,
    String? initialPaymentStatus,
    String? initialSort,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrdersListScreen(
          initialStatus: initialStatus,
          initialPaymentStatus: initialPaymentStatus,
          initialSort: initialSort,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return AppScaffold(
      title: 'Dashboard',
      child: _loading
          ? const LoadingView()
          : _orders.isEmpty
              ? EmptyState(
                  message: 'No orders yet.',
                  icon: Icons.dashboard_outlined,
                  actionLabel: Permissions.canCreateOrder(Session.role)
                      ? 'Create First Order'
                      : null,
                  onAction: Permissions.canCreateOrder(Session.role)
                      ? _openCreateOrder
                      : null,
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 24),
                      _buildKpiGrid(context, isTablet),
                      const SizedBox(height: 24),
                      _buildPendingBreakdown(context),
                      const SizedBox(height: 24),
                      _buildQuickActions(context),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Branch',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          'Today',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  Widget _buildKpiGrid(BuildContext context, bool isTablet) {
    final s = _summary;
    if (s == null) return const SizedBox.shrink();

    final crossAxisCount = isTablet ? 4 : 2;
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _KpiCard(
          title: "Today's Sales",
          value: MoneyText(s.todaySales, emphasis: true),
          icon: Icons.point_of_sale,
        ),
        _KpiCard(
          title: "Today's Orders",
          value: Text('${s.todayOrders}', style: Theme.of(context).textTheme.headlineSmall),
          icon: Icons.receipt_long,
        ),
        _KpiCard(
          title: 'Pending Jobs',
          value: Text('${s.pendingJobs}', style: Theme.of(context).textTheme.headlineSmall),
          icon: Icons.pending_actions,
        ),
        _KpiCard(
          title: 'Outstanding Balance',
          value: MoneyText(s.outstandingBalance, emphasis: true),
          icon: Icons.account_balance_wallet,
        ),
      ],
    );
  }

  Widget _buildPendingBreakdown(BuildContext context) {
    final s = _summary;
    if (s == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pending breakdown',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text('New'),
                trailing: Text('${s.newCount}', style: Theme.of(context).textTheme.titleMedium),
                onTap: () => _openOrders(initialStatus: 'new'),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Printing'),
                trailing: Text('${s.printingCount}', style: Theme.of(context).textTheme.titleMedium),
                onTap: () => _openOrders(initialStatus: 'printing'),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Ready'),
                trailing: Text('${s.readyCount}', style: Theme.of(context).textTheme.titleMedium),
                onTap: () => _openOrders(initialStatus: 'ready'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Quick actions',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            RoleGuard(
              allowed: Permissions.canCreateOrder(Session.role),
              child: _QuickActionChip(
                label: 'New Order',
                icon: Icons.add,
                onTap: _openCreateOrder,
              ),
            ),
            _QuickActionChip(
              label: 'Pending',
              icon: Icons.pending,
              onTap: () => _openOrders(initialStatus: 'new'),
            ),
            _QuickActionChip(
              label: 'Unpaid / Partial',
              icon: Icons.payments,
              onTap: () => _openOrders(initialPaymentStatus: 'unpaid'),
            ),
            _QuickActionChip(
              label: 'Due Soon',
              icon: Icons.schedule,
              onTap: () => _openOrders(initialSort: 'due_soon'),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final Widget value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            value,
          ],
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
