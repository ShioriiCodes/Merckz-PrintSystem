import 'package:flutter/material.dart';
import 'screens/auth/login_screen.dart';
import 'shells/manager_shell.dart';
import 'shells/staff_shell.dart';

/// Demo role for UI routing (Phase 0/1 only).
enum AppRole { manager, staff }

/// Mock auth state (UI only). Replace with Firebase Auth in Phase 2+.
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
