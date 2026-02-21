import 'package:flutter/material.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/permissions.dart';
import '../../../core/utils/session.dart';
import '../../../core/utils/ui_feedback.dart';
import '../../../data/services/orders_service_locator.dart';
import '../../../domain/models/audit_log_model.dart';
import '../../../domain/models/order_model.dart';
import '../../../domain/models/payment_model.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/money_text.dart';
import '../../widgets/order_image.dart';
import '../../widgets/role_guard.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_chip.dart';
import 'add_payment_screen.dart';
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
  List<PaymentModel> _payments = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final o = await ordersService.getOrderById(widget.orderId);
      final payments = o != null
          ? await paymentsService.listPayments(widget.orderId)
          : <PaymentModel>[];
      if (mounted) {
        setState(() {
          _order = o;
          _payments = payments;
          _loading = false;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _openEdit() async {
    if (_order == null) return;
    if (!Permissions.canUpdateOrder(Session.role)) {
      if (mounted) UiFeedback.showAppSnackBar(context, 'Not allowed', isError: true);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CreateOrderScreen(editOrder: _order),
      ),
    );
    _load();
    widget.onOrderUpdated?.call();
  }

  Future<void> _openAddPayment() async {
    if (_order == null) return;
    if (!Permissions.canCreatePayment(Session.role)) {
      if (mounted) UiFeedback.showAppSnackBar(context, 'Not allowed', isError: true);
      return;
    }
    final order = _order!;
    final isTablet = Responsive.isTablet(context);
    if (isTablet) {
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AddPaymentScreen(
          orderId: order.id,
          orderTotalAmount: order.totalAmount,
          currentPaidAmount: order.paidAmount,
          currentBalance: order.balance,
          onPaymentRecorded: () {
            _load();
            widget.onOrderUpdated?.call();
          },
          showAsDialog: true,
        ),
      );
    } else {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => AddPaymentScreen(
            orderId: order.id,
            orderTotalAmount: order.totalAmount,
            currentPaidAmount: order.paidAmount,
            currentBalance: order.balance,
            onPaymentRecorded: () {
              _load();
              widget.onOrderUpdated?.call();
            },
          ),
        ),
      );
    }
    if (mounted) {
      _load();
      widget.onOrderUpdated?.call();
    }
  }

  Future<void> _updateStatus() async {
    if (_order == null) return;
    if (!Permissions.canUpdateOrder(Session.role)) {
      if (mounted) UiFeedback.showAppSnackBar(context, 'Not allowed', isError: true);
      return;
    }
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
      final order = _order!;
      final confirmed = await UiFeedback.showConfirmDialog(
        context,
        title: 'Update status?',
        message: 'Change from ${OrderModel.orderStatusLabel(order.status)} to ${OrderModel.orderStatusLabel(picked)}.',
        confirmText: 'Update',
      );
      if (!confirmed || !mounted) return;
      final beforeStatus = OrderModel.orderStatusLabel(order.status);
      final afterStatus = OrderModel.orderStatusLabel(picked);
      final updated = order.copyWith(status: picked);
      try {
        await ordersService.updateOrder(updated);
        await auditLogsService.logOrderStatusChanged(
          orderId: order.id,
          beforeStatus: beforeStatus,
          afterStatus: afterStatus,
          branchId: order.branchId,
        );
        if (mounted) UiFeedback.showAppSnackBar(context, 'Status updated');
        _load();
        widget.onOrderUpdated?.call();
      } catch (e) {
        if (mounted) UiFeedback.showAppSnackBar(context, 'Failed: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return AppScaffold(
        title: 'Order',
        child: const LoadingView(),
      );
    }
    if (_error != null) {
      return AppScaffold(
        title: 'Order',
        child: ErrorView(
          message: _error!,
          retryLabel: 'Retry',
          onRetry: _load,
        ),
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
            Text('Payments', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_payments.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'No payments yet.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      RoleGuard(
                        allowed: Permissions.canCreatePayment(Session.role),
                        child: SecondaryButton(
                          label: 'Add Payment',
                          onPressed: _openAddPayment,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._payments.map((p) => ListTile(
                          title: MoneyText(p.amount.toDouble(), emphasis: true),
                          subtitle: Text(
                            '${PaymentModel.methodLabel(p.method)} • ${p.paidAt.toIso8601String().split('T').first}'
                            '${p.note != null && p.note!.isNotEmpty ? '\n${p.note}' : ''}',
                          ),
                          isThreeLine: p.note != null && p.note!.isNotEmpty,
                        )),
                    const Divider(height: 1),
                    RoleGuard(
                      allowed: Permissions.canCreatePayment(Session.role),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: SecondaryButton(
                          label: 'Add Payment',
                          onPressed: _openAddPayment,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            Text('Activity', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            StreamBuilder<List<AuditLogModel>>(
              stream: auditLogsService.watchLogsForOrder(
                orderId: order.id,
                branchId: order.branchId,
              ),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Could not load activity. ${snapshot.error}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  );
                }
                final logs = snapshot.data ?? [];
                if (logs.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'No activity yet.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  );
                }
                return Card(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: logs.map((log) {
                      final shortUid = log.actorUid.length > 12
                          ? '${log.actorUid.substring(0, 12)}…'
                          : log.actorUid;
                      final dateStr = _formatLogDate(log.createdAt);
                      return ListTile(
                        title: Text(
                          log.message,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${log.actorRole} • $shortUid • $dateStr',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: RoleGuard(
                    allowed: Permissions.canUpdateOrder(Session.role),
                    child: OutlinedButton.icon(
                      onPressed: _openEdit,
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Edit Order'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RoleGuard(
                    allowed: Permissions.canUpdateOrder(Session.role),
                    child: OutlinedButton.icon(
                      onPressed: _updateStatus,
                      icon: const Icon(Icons.update, size: 18),
                      label: const Text('Update Status'),
                    ),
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

  static String _formatLogDate(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final logDay = DateTime(d.year, d.month, d.day);
    if (logDay == today) {
      return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    }
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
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
