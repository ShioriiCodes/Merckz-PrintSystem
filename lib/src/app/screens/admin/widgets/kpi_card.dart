import 'package:flutter/material.dart';

import '../../../widgets/metric_card.dart';

class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    this.icon,
    this.onTap,
  });

  final String title;
  final String value;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MetricCard(
      title: title,
      value: value,
      subtitle: subtitle,
      icon: icon,
      onTap: onTap,
    );
  }
}

