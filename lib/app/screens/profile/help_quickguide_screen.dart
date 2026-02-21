import 'package:flutter/material.dart';
import '../../widgets/app_scaffold.dart';

/// Static training / quick guide for staff and managers.
class HelpQuickguideScreen extends StatelessWidget {
  const HelpQuickguideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Quick Guide',
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Staff & Manager steps',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          _StepItem(
            number: 1,
            title: 'Create order',
            body: 'Go to Orders → tap +. Fill customer name, product type, total amount. Add images and due date if needed. Tap Create order.',
          ),
          _StepItem(
            number: 2,
            title: 'Update status',
            body: 'Open an order → tap Update Status. Choose New → Printing → Ready → Released, or Cancelled when needed.',
          ),
          _StepItem(
            number: 3,
            title: 'Add payment',
            body: 'Open an order → tap Add Payment. Enter amount and method (Cash, GCash, Bank). Record partial or full payment.',
          ),
          _StepItem(
            number: 4,
            title: 'Close day (Manager only)',
            body: 'Go to Reports → Daily Cut-Off. Select the date, review totals, add an optional note, then tap Close Day. This saves a snapshot and cannot be changed later.',
          ),
          const SizedBox(height: 24),
          Text(
            'Need more help? Contact your branch manager or admin.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.number,
    required this.title,
    required this.body,
  });

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            child: Text('$number', style: const TextStyle(fontSize: 14)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
