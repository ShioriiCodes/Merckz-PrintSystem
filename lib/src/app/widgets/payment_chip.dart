import 'package:flutter/material.dart';

import '../../domain/models/order.dart';

class PaymentChip extends StatelessWidget {
  const PaymentChip({super.key, required this.state, this.compact = false});

  final PaymentState state;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, fg, label) = _style(cs, state);

    return Chip(
      padding: compact ? EdgeInsets.zero : null,
      labelPadding: compact ? const EdgeInsets.symmetric(horizontal: 8) : null,
      visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
      backgroundColor: bg,
      side: BorderSide(color: fg.withValues(alpha: 0.18)),
      label: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
      ),
    );
  }

  static (Color, Color, String) _style(ColorScheme cs, PaymentState s) {
    return switch (s) {
      PaymentState.unpaid => (cs.error.withValues(alpha: 0.08), cs.error, 'Unpaid'),
      PaymentState.partial =>
        (cs.tertiary.withValues(alpha: 0.12), cs.tertiary, 'Partial'),
      PaymentState.paid =>
        (Colors.green.withValues(alpha: 0.12), Colors.green[800]!, 'Paid'),
    };
  }
}

