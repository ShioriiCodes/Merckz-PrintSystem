import 'package:flutter/material.dart';
import 'cutoff/daily_cutoff_screen.dart';
import '../../widgets/app_scaffold.dart';

/// Reports home: cards to navigate to Daily Cut-Off, etc.
class ReportsHomeScreen extends StatelessWidget {
  const ReportsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Reports',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Daily Cut-Off'),
              subtitle: const Text('Branch cash monitoring & close day'),
              leading: const Icon(Icons.account_balance_wallet),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DailyCutoffScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
