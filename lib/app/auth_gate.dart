import 'package:flutter/material.dart';
import '../core/utils/permissions.dart';
import 'screens/auth/login_screen.dart';
import 'shells/manager_shell.dart';
import 'shells/staff_shell.dart';

export '../core/utils/permissions.dart' show AppRole;

/// Mock auth state (UI only). Replace with Firebase Auth later.
class AppAuthState extends ChangeNotifier {
  AppAuthState._();
  static final AppAuthState instance = AppAuthState._();

  bool _isLoggedIn = false;
  String _email = '';
  AppRole _role = AppRole.staff;

  bool get isLoggedIn => _isLoggedIn;
  String get email => _email;
  AppRole get role => _role;

  static void login({required String email, required AppRole role}) {
    instance._isLoggedIn = true;
    instance._email = email;
    instance._role = role;
    instance.notifyListeners();
  }

  static void logout() {
    instance._isLoggedIn = false;
    instance._email = '';
    instance._role = AppRole.staff;
    instance.notifyListeners();
  }
}

/// Routes: not logged in => Login; manager => ManagerShell; staff => StaffShell.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppAuthState.instance,
      builder: (context, _) {
        if (!AppAuthState.instance.isLoggedIn) {
          return const LoginScreen();
        }
        switch (AppAuthState.instance.role) {
          case AppRole.manager:
            return const ManagerShell();
          case AppRole.staff:
            return const StaffShell();
        }
      },
    );
  }
}
