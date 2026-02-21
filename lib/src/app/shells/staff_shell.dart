import 'package:flutter/material.dart';

import 'package:merczprintsystem/src/data/repositories/auth_repository.dart';
import 'package:merczprintsystem/src/domain/models/auth_user_profile.dart';
import 'role_shell_scaffold.dart';

class StaffShell extends StatelessWidget {
  const StaffShell({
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
          label: 'Encode',
          title: 'Staff • Encode Order',
          icon: Icons.add_circle_outline,
          selectedIcon: Icons.add_circle_rounded,
          child: ShellPlaceholderScreen(title: 'Encode Order'),
        ),
        RoleShellTab(
          label: 'Orders',
          title: 'Staff • Orders List',
          icon: Icons.list_alt_outlined,
          selectedIcon: Icons.list_alt_rounded,
          child: ShellPlaceholderScreen(title: 'Orders List'),
        ),
      ],
    );
  }
}

