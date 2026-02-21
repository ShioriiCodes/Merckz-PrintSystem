import 'package:flutter/material.dart';

import '../../../app/widgets/empty_state.dart';
import '../../../app/widgets/section_card.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/repositories/orders_repository.dart';
import '../../../data/repositories/payments_repository.dart';
import '../../../data/services/payment_service.dart';

class AdminOrderDetailsScreen extends StatelessWidget {
  const AdminOrderDetailsScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: _OrderDetailsBody(orderId: orderId),
    );
  }
}

class _OrderDetailsBody extends StatefulWidget {
  const _OrderDetailsBody({required this.orderId});
  final String orderId;

  @override
  State<_OrderDetailsBody> createState() => _OrderDetailsBodyState();
}

class _OrderDetailsBodyState extends State<_OrderDetailsBody> {
  final _ordersRepo = OrdersRepository();
  final _paymentsRepo = PaymentsRepository();
  final _paymentService = PaymentService();

  @override
  Widget build(BuildContext context) {
    final id = widget.orderId;

    return StreamBuilder<OrderDoc?>(
      stream: _ordersRepo.watchOrder(id),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final order = snap.data;
        if (order == null) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.x4),
            children: const [
              EmptyState(
                icon: Icons.error_outline,
                title: 'Order not found',
                message: 'This order may have been deleted.',
              ),
            ],
          );
        }

        final created = order.createdAt?.toDate();
        final updated = order.updatedAt?.toDate();
        final due = order.dueDate?.toDate();

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.x4),
          children: [
            SectionCard(
              title: 'Overview',
              trailing: FilledButton.icon(
                onPressed: () => _openRecordPayment(context, id, order),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Record Payment'),
              ),
              child: Column(
                children: [
                  _kv(context, 'Order ID', order.id),
                  _kv(context, 'Branch', order.branchId),
                  _kv(context, 'Customer', order.customerName.isEmpty ? '—' : order.customerName),
                  _kv(context, 'Contact', order.contact.isEmpty ? '—' : order.contact),
                  _kv(context, 'Product', order.productType.isEmpty ? '—' : order.productType),
                  _kv(context, 'Status', order.status),
                  _kv(context, 'Payment', order.paymentStatus),
                  _kv(context, 'Total', Formatters.php(order.totalAmount)),
                  _kv(context, 'Paid', Formatters.php(order.paidAmount)),
                  _kv(context, 'Balance', Formatters.php(order.balance)),
                  if (due != null) _kv(context, 'Due date', Formatters.dateTime(due)),
                  if (created != null) _kv(context, 'Created', Formatters.dateTime(created)),
                  if (updated != null) _kv(context, 'Updated', Formatters.dateTime(updated)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x4),
            SectionCard(
              title: 'Payments',
              trailing: const Text('Latest 50'),
              child: StreamBuilder<List<PaymentDoc>>(
                stream: _paymentsRepo.watchPayments(orderId: id, limit: 50),
                builder: (context, pSnap) {
                  if (pSnap.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(12),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final payments = pSnap.data ?? const <PaymentDoc>[];
                  if (payments.isEmpty) {
                    return const EmptyState(
                      icon: Icons.payments_outlined,
                      title: 'No payments yet',
                      message: 'Record a payment to start tracking collections.',
                    );
                  }

                  return Column(
                    children: [
                      for (final p in payments) ...[
                        _PaymentTile(payment: p),
                        const Divider(height: 1),
                      ],
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.x6),
          ],
        );
      },
    );
  }

  Widget _kv(BuildContext context, String k, String v) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              k,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              v.isEmpty ? '—' : v,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openRecordPayment(
    BuildContext context,
    String orderId,
    OrderDoc order,
  ) async {
    final res = await showModalBottomSheet<_RecordPaymentResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RecordPaymentSheet(order: order),
    );
    if (res == null) return;

    try {
      await _paymentService.addPayment(
        orderId: orderId,
        amount: res.amount,
        method: res.method,
        note: res.note,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment recorded.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({required this.payment});
  final PaymentDoc payment;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final paidAt = payment.paidAt?.toDate();

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadii.s),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: const Icon(Icons.payments_outlined),
      ),
      title: Text(Formatters.php(payment.amount)),
      subtitle: Text(
        [
          payment.method,
          if (paidAt != null) Formatters.dateTime(paidAt),
          if (payment.note.trim().isNotEmpty) payment.note.trim(),
        ].join(' • '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        payment.recordedByUid.isEmpty ? '' : payment.recordedByUid,
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: cs.onSurfaceVariant),
      ),
    );
  }
}

class _RecordPaymentSheet extends StatefulWidget {
  const _RecordPaymentSheet({required this.order});
  final OrderDoc order;

  @override
  State<_RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<_RecordPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _method = 'cash';

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final cs = Theme.of(context).colorScheme;
    final bal = widget.order.balance;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.x4,
        right: AppSpacing.x4,
        top: AppSpacing.x4,
        bottom: bottom + AppSpacing.x4,
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Record Payment',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Remaining balance: ${Formatters.php(bal)}',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.x3),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                ),
                validator: (v) {
                  final raw = (v ?? '').trim();
                  if (raw.isEmpty) return 'Amount is required.';
                  final amount = double.tryParse(raw);
                  if (amount == null) return 'Enter a valid number.';
                  if (amount <= 0) return 'Amount must be greater than 0.';
                  if (amount > bal + 0.0001) return 'Amount exceeds balance.';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.x3),
              DropdownButtonFormField<String>(
                key: ValueKey(_method),
                initialValue: _method,
                decoration: const InputDecoration(labelText: 'Method'),
                items: const [
                  DropdownMenuItem(value: 'cash', child: Text('Cash')),
                  DropdownMenuItem(value: 'gcash', child: Text('GCash')),
                  DropdownMenuItem(value: 'bank', child: Text('Bank')),
                ],
                onChanged: (v) => setState(() => _method = v ?? _method),
              ),
              const SizedBox(height: AppSpacing.x3),
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.x4),
              FilledButton(
                onPressed: () {
                  final ok = _formKey.currentState?.validate() ?? false;
                  if (!ok) return;
                  final amount = double.parse(_amountCtrl.text.trim());
                  Navigator.of(context).pop(
                    _RecordPaymentResult(
                      amount: amount,
                      method: _method,
                      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
                    ),
                  );
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordPaymentResult {
  const _RecordPaymentResult({
    required this.amount,
    required this.method,
    required this.note,
  });

  final double amount;
  final String method;
  final String? note;
}

