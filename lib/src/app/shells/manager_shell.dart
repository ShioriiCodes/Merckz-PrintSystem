import 'package:flutter/material.dart';

import 'package:merczprintsystem/src/data/repositories/auth_repository.dart';
import 'package:merczprintsystem/src/domain/models/auth_user_profile.dart';
import 'role_shell_scaffold.dart';

class ManagerShell extends StatelessWidget {
  const ManagerShell({
    super.key,
    required this.profile,
    required this.authRepository,
  });

  final AuthUserProfile profile;
  final AuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    return RoleShellScaffold(
      profile: profile,
      authRepository: authRepository,
      tabs: const [
        RoleShellTab(
          label: 'Dashboard',
          title: 'Manager • Branch Dashboard',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
          child: ShellPlaceholderScreen(title: 'Branch Dashboard'),
        ),
        RoleShellTab(
          label: 'Orders',
          title: 'Manager • Orders',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long_rounded,
          child: ShellPlaceholderScreen(title: 'Orders'),
        ),
      ],
    );
  }
}

