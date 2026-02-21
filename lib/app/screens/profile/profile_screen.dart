import 'package:flutter/material.dart';
import '../../../core/utils/app_config.dart';
import '../../../core/utils/version_helper.dart';
import '../../auth_gate.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/secondary_button.dart';
import 'help_quickguide_screen.dart';

/// Placeholder profile: name, role, branch (mock), logout, version, help link.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final email = AppAuthState.instance.email;
    final role = AppAuthState.instance.role;

    return AppScaffold(
      title: 'Profile',
      child: ListView(
        shrinkWrap: true,
        children: [
          const SizedBox(height: 24),
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(email),
            subtitle: Text('${role.name.toUpperCase()} • Branch: Main (mock)'),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Quick Guide'),
            subtitle: const Text('Create order, status, payment, close day'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const HelpQuickguideScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          SecondaryButton(
            label: 'Logout',
            onPressed: () {
              AppAuthState.logout();
            },
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              '${AppConfig.appName} ${VersionHelper.versionLabel} • ${AppConfig.environmentName}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
