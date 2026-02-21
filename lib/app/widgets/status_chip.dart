import 'package:flutter/material.dart';

/// Chip for order status or payment status with consistent colors.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.variant = StatusChipVariant.neutral,
  });

  final String label;
  final StatusChipVariant variant;

  static Color _colorFor(StatusChipVariant v) {
    switch (v) {
      case StatusChipVariant.success:
        return const Color(0xFF38A169);
      case StatusChipVariant.warning:
        return const Color(0xFFD69E2E);
      case StatusChipVariant.error:
        return const Color(0xFFE53E3E);
      case StatusChipVariant.info:
        return const Color(0xFF3182CE);
      case StatusChipVariant.neutral:
        return const Color(0xFF718096);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(variant);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

enum StatusChipVariant { success, warning, error, info, neutral }
