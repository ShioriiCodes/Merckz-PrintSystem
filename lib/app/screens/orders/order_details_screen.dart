import 'package:flutter/material.dart';
import '../../../data/services/orders_service_locator.dart';
import '../../../domain/models/order_model.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/money_text.dart';
import '../../widgets/order_image.dart';
import '../../widgets/status_chip.dart';
import 'create_order_screen.dart';

/// Order details: header chips, summary, customer, due date, images. Edit + Update status.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({
    super.key,
    required this.orderId,
    this.onOrderUpdated,
  });

  final String orderId;
  final VoidCallback? onOrderUpdated;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  OrderModel? _order;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final o = await ordersService.getOrderById(widget.orderId);
    if (mounted) {
      setState(() {
        _order = o;
        _loading = false;
      });
    }
  }

  Future<void> _openEdit() async {
    if (_order == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CreateOrderScreen(editOrder: _order),
      ),
    );
    _load();
    widget.onOrderUpdated?.call();
  }

  Future<void> _updateStatus() async {
    if (_order == null) return;
    final picked = await showModalBottomSheet<OrderStatus>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: OrderStatus.values.map((s) {
            return ListTile(
              title: Text(OrderModel.orderStatusLabel(s)),
              onTap: () => Navigator.pop(context, s),
            );
          }).toList(),
        ),
      ),
    );
    if (picked != null && mounted) {
      final updated = _order!.copyWith(status: picked);
      await ordersService.updateOrder(updated);
      _load();
      widget.onOrderUpdated?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return AppScaffold(
        title: 'Order',
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    final order = _order;
    if (order == null) {
      return AppScaffold(
        title: 'Order',
        child: const Center(child: Text('Order not found')),
      );
    }

    return AppScaffold(
      title: 'Order #${order.id}',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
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
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'Total',
                    child: MoneyText(order.totalAmount, emphasis: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    label: 'Paid',
                    child: MoneyText(order.paidAmount),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    label: 'Balance',
                    child: MoneyText(order.balance),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(),
            ListTile(
              title: const Text('Customer'),
              subtitle: Text(order.customerName),
            ),
            if (order.contact != null && order.contact!.isNotEmpty)
              ListTile(
                title: const Text('Contact'),
                subtitle: Text(order.contact!),
              ),
            ListTile(
              title: const Text('Product'),
              subtitle: Text(order.productType),
            ),
            if (order.quantity != null)
              ListTile(
                title: const Text('Quantity'),
                subtitle: Text('${order.quantity}'),
              ),
            if (order.dueDate != null)
              ListTile(
                title: const Text('Due date'),
                subtitle: Text(
                    order.dueDate!.toIso8601String().split('T').first),
              ),
            const SizedBox(height: 16),
            if (order.imageUrls.isNotEmpty) ...[
              Text('Images', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: order.imageUrls.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    return OrderImage(
                      source: order.imageUrls[i],
                      width: 100,
                      height: 100,
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
            // TODO: Phase 2 — Payments UI
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Payments: Coming in Phase 2'),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _openEdit,
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Edit Order'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _updateStatus,
                    icon: const Icon(Icons.update, size: 18),
                    label: const Text('Update Status'),
                  ),
                ),
              ],
            ),
          ],
        ),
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            child,
          ],
        ),
      ),
    );
  }
}
