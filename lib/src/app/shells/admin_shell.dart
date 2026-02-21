import 'package:flutter/material.dart';

import 'package:merczprintsystem/src/data/repositories/auth_repository.dart';
import 'package:merczprintsystem/src/app/screens/admin/create_user_screen.dart';
import 'package:merczprintsystem/src/app/screens/admin/admin_dashboard_screen.dart';
import 'package:merczprintsystem/src/app/screens/admin/branches_screen.dart';
import 'package:merczprintsystem/src/app/screens/admin/admin_orders_screen.dart';
import 'package:merczprintsystem/src/app/screens/admin/reports_screen.dart';
import 'package:merczprintsystem/src/domain/models/auth_user_profile.dart';
import 'role_shell_scaffold.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({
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
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CreateUserScreen(adminProfile: profile),
              ),
            );
          },
          child: const Text('Create user'),
        ),
      ],
      tabs: [
        const RoleShellTab(
          label: 'Dashboard',
          title: 'Admin • Dashboard',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
          child: AdminDashboardScreen(),
        ),
        const RoleShellTab(
          label: 'Branches',
          title: 'Admin • Branches',
          icon: Icons.store_outlined,
          selectedIcon: Icons.store_rounded,
          child: BranchesScreen(),
        ),
        const RoleShellTab(
          label: 'Orders',
          title: 'Admin • Orders',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long_rounded,
          child: AdminOrdersScreen(),
        ),
        const RoleShellTab(
          label: 'Reports',
          title: 'Admin • Reports',
          icon: Icons.bar_chart_outlined,
          selectedIcon: Icons.bar_chart_rounded,
          child: ReportsScreen(),
        ),
      ],
    );
  }
}

