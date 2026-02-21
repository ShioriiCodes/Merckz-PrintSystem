import 'package:flutter/material.dart';
import '../../../core/utils/permissions.dart';
import '../../../core/utils/session.dart';
import '../../../core/utils/ui_feedback.dart';
import '../../../data/services/orders_service_locator.dart';
import '../../../domain/models/order_model.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/money_text.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/status_chip.dart';
import 'order_details_screen.dart';
import 'create_order_screen.dart';

/// Orders list: search, filters, sort, cards. Tap -> OrderDetailsScreen.
/// Optional initial filters (e.g. from Dashboard quick actions).
class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({
    super.key,
    this.initialStatus,
    this.initialPaymentStatus,
    this.initialSort,
  });

  final String? initialStatus;
  final String? initialPaymentStatus;
  final String? initialSort;

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _statusFilter;
  String? _paymentFilter;
  String _sortBy = 'newest';
  List<OrderModel> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialStatus != null) _statusFilter = widget.initialStatus;
    if (widget.initialPaymentStatus != null) _paymentFilter = widget.initialPaymentStatus;
    if (widget.initialSort != null) _sortBy = widget.initialSort!;
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await ordersService.listOrders(
      query: _query.isEmpty ? null : _query,
      status: _statusFilter,
      paymentStatus: _paymentFilter,
      sortBy: _sortBy,
    );
    if (mounted) {
      setState(() {
        _orders = list;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetails(OrderModel order) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderDetailsScreen(
          orderId: order.id,
          onOrderUpdated: _load,
        ),
      ),
    );
  }

  void _openCreate() async {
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

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Orders',
      actions: [
        RoleGuard(
          allowed: Permissions.canCreateOrder(Session.role),
          child: IconButton(
            icon: const Icon(Icons.add),
            onPressed: _openCreate,
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search by customer or product type...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (_) => setState(() => _query = _searchController.text),
            onSubmitted: (_) {
              setState(() => _query = _searchController.text);
              _load();
            },
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildChip('Status', _statusFilter, [
                  'new', 'printing', 'ready', 'released', 'cancelled',
                ], (v) {
                  setState(() {
                    _statusFilter = _statusFilter == v ? null : v;
                    _load();
                  });
                }),
                const SizedBox(width: 8),
                _buildChip('Payment', _paymentFilter, [
                  'unpaid', 'partial', 'paid',
                ], (v) {
                  setState(() {
                    _paymentFilter = _paymentFilter == v ? null : v;
                    _load();
                  });
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _sortBy,
            decoration: const InputDecoration(
              labelText: 'Sort',
              isDense: true,
            ),
            items: const [
              DropdownMenuItem(value: 'newest', child: Text('Newest')),
              DropdownMenuItem(value: 'due_soon', child: Text('Due Soon')),
              DropdownMenuItem(value: 'highest_amount', child: Text('Highest Amount')),
            ],
            onChanged: (v) {
              if (v != null) {
                setState(() {
                  _sortBy = v;
                  _load();
                });
              }
            },
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _loading
                ? const LoadingView()
                : _orders.isEmpty
                    ? EmptyState(
                        message: 'No orders match your filters.',
                        actionLabel: 'Create order',
                        onAction: _openCreate,
                      )
                    : ListView.builder(
                        itemCount: _orders.length,
                        itemBuilder: (context, i) {
                          final o = _orders[i];
                          return _OrderCard(
                            order: o,
                            onTap: () => _openDetails(o),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(
    String label,
    String? selected,
    List<String> options,
    void Function(String) onSelect,
  ) {
    return Wrap(
      spacing: 6,
      children: [
        Text('$label:', style: Theme.of(context).textTheme.bodySmall),
        ...options.map((v) => FilterChip(
              label: Text(v),
              selected: selected == v,
              onSelected: (_) => onSelect(v),
            )),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final OrderModel order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(order.customerName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(order.productType),
            const SizedBox(height: 4),
            Row(
              children: [
                MoneyText(order.totalAmount, emphasis: true),
                const SizedBox(width: 12),
                Text('Balance: ', style: Theme.of(context).textTheme.bodySmall),
                MoneyText(order.balance),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                StatusChip(
                  label: OrderModel.orderStatusLabel(order.status),
                  variant: _statusVariant(order.status),
                ),
                StatusChip(
                  label: OrderModel.paymentStatusLabel(order.paymentStatus),
                  variant: _paymentVariant(order.paymentStatus),
                ),
              ],
            ),
          ],
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  StatusChipVariant _statusVariant(OrderStatus s) {
    switch (s) {
      case OrderStatus.newOrder:
        return StatusChipVariant.info;
      case OrderStatus.printing:
        return StatusChipVariant.warning;
      case OrderStatus.ready:
        return StatusChipVariant.success;
      case OrderStatus.released:
        return StatusChipVariant.neutral;
      case OrderStatus.cancelled:
        return StatusChipVariant.error;
    }
  }

  StatusChipVariant _paymentVariant(PaymentStatus p) {
    switch (p) {
      case PaymentStatus.unpaid:
        return StatusChipVariant.error;
      case PaymentStatus.partial:
        return StatusChipVariant.warning;
      case PaymentStatus.paid:
        return StatusChipVariant.success;
    }
  }
}
