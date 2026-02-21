import 'package:flutter/material.dart';

/// Displays amount in Philippine Peso format (₱ with 2 decimals).
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.style,
    this.emphasis = false,
  });

  final double amount;
  final TextStyle? style;
  final bool emphasis;

  static String format(double value) {
    return '₱${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? Theme.of(context).textTheme.bodyMedium;
    final textStyle = emphasis
        ? baseStyle?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.primary,
          )
        : baseStyle;
    return Text(format(amount), style: textStyle);
  }
}
