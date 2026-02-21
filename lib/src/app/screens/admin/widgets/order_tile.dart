import 'package:flutter/material.dart';

import '../../../../core/theme/spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../domain/models/order.dart';
import '../../../widgets/payment_chip.dart';
import '../../../widgets/status_chip.dart';
import '../../../../data/repositories/orders_repository.dart';

class AdminOrderTile extends StatelessWidget {
  const AdminOrderTile({
    super.key,
    required this.order,
    this.onTap,
    this.trailing,
  });

  final OrderDoc order;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final created = order.createdAt?.toDate();

    final status = _parseStatus(order.status);
    final payment = _parsePayment(order.paymentStatus);

    final subtitleParts = <String>[
      if (order.branchId.trim().isNotEmpty) order.branchId.trim(),
      if (created != null) Formatters.dateTime(created),
    ];

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.m),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadii.s),
                  border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
                ),
                child: const Icon(Icons.receipt_long_rounded),
              ),
              const SizedBox(width: AppSpacing.x3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (order.customerName.trim().isEmpty)
                          ? 'Customer'
                          : order.customerName.trim(),
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      (order.productType.trim().isEmpty)
                          ? 'Product'
                          : order.productType.trim(),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitleParts.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        subtitleParts.join(' • '),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusChip(status: status, compact: true),
                        PaymentChip(state: payment, compact: true),
                        _MoneyPill(
                          label: 'Total',
                          value: Formatters.php(order.totalAmount),
                        ),
                        _MoneyPill(
                          label: 'Paid',
                          value: Formatters.php(order.paidAmount),
                        ),
                        _MoneyPill(
                          label: 'Bal',
                          value: Formatters.php(order.balance),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.x2),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  OrderStatus _parseStatus(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'new' => OrderStatus.newOrder,
      'printing' => OrderStatus.inProduction,
      'ready' => OrderStatus.ready,
      'released' => OrderStatus.released,
      'cancelled' => OrderStatus.cancelled,
      _ => OrderStatus.newOrder,
    };
  }

  PaymentState _parsePayment(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'unpaid' => PaymentState.unpaid,
      'partial' => PaymentState.partial,
      'paid' => PaymentState.paid,
      _ => PaymentState.unpaid,
    };
  }
}

class _MoneyPill extends StatelessWidget {
  const _MoneyPill({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context)
            .textTheme
            .labelMedium
            ?.copyWith(color: cs.onSurface),
      ),
    );
  }
}

