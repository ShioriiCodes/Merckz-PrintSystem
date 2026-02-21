import 'package:flutter/material.dart';

import '../../domain/models/order.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.compact = false});

  final OrderStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, fg) = _colors(cs, status);

    return Chip(
      padding: compact ? EdgeInsets.zero : null,
      labelPadding: compact ? const EdgeInsets.symmetric(horizontal: 8) : null,
      visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
      backgroundColor: bg,
      side: BorderSide(color: fg.withValues(alpha: 0.18)),
      label: Text(
        _label(status),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
      ),
    );
  }

  static String _label(OrderStatus s) => switch (s) {
        OrderStatus.newOrder => 'New',
        OrderStatus.inProduction => 'In Production',
        OrderStatus.ready => 'Ready',
        OrderStatus.released => 'Released',
        OrderStatus.cancelled => 'Cancelled',
      };

  static (Color, Color) _colors(ColorScheme cs, OrderStatus s) {
    return switch (s) {
      OrderStatus.newOrder => (cs.primary.withValues(alpha: 0.10), cs.primary),
      OrderStatus.inProduction =>
        (cs.tertiary.withValues(alpha: 0.12), cs.tertiary),
      OrderStatus.ready =>
        (Colors.green.withValues(alpha: 0.12), Colors.green[800]!),
      OrderStatus.released =>
        (cs.secondary.withValues(alpha: 0.12), cs.secondary),
      OrderStatus.cancelled => (cs.error.withValues(alpha: 0.10), cs.error),
    };
  }
}

