import 'package:flutter/material.dart';
import '../../auth_gate.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/secondary_button.dart';

/// Placeholder profile: name, role, branch (mock), logout.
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
          const SizedBox(height: 24),
          SecondaryButton(
            label: 'Logout',
            onPressed: () {
              AppAuthState.logout();
            },
          ),
        ],
      ),
    );
  }
}
