import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:merczprintsystem/src/app/screens/auth/login_screen.dart';
import 'package:merczprintsystem/src/app/shells/admin_shell.dart';
import 'package:merczprintsystem/src/app/shells/manager_shell.dart';
import 'package:merczprintsystem/src/app/shells/staff_shell.dart';
import 'package:merczprintsystem/src/data/repositories/auth_repository.dart';
import 'package:merczprintsystem/src/data/repositories/user_repository.dart';
import 'package:merczprintsystem/src/domain/models/auth_user_profile.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthRepository _authRepository;
  late final UserRepository _userRepository;

  String? _loginBanner;
  String? _loadingMessage;
  bool _handlingInvalidProfile = false;

  @override
  void initState() {
    super.initState();
    _authRepository = AuthRepository();
    _userRepository = UserRepository();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authRepository.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _FullScreenLoader(label: 'Checking session...');
        }

        if (user == null) {
          _handlingInvalidProfile = false;
          return LoginScreen(
            authRepository: _authRepository,
            bannerMessage: _loginBanner,
          );
        }

        return FutureBuilder<AuthUserProfile?>(
          future: _userRepository.getProfile(user.uid),
          builder: (context, profileSnap) {
            if (profileSnap.connectionState == ConnectionState.waiting) {
              return _FullScreenLoader(
                label: _loadingMessage ?? 'Loading profile...',
              );
            }

            final profile = profileSnap.data;

            if (profile == null) {
              return _handleInvalidProfileAndShowMessage(
                message:
                    'Profile not found. Your account is not yet provisioned.',
              );
            }

            if (!profile.isActive) {
              return _handleInvalidProfileAndShowMessage(
                message: 'Account disabled. Please contact your administrator.',
              );
            }

            _loginBanner = null;

            return switch (profile.role) {
              AuthUserRole.admin => AdminShell(
                  profile: profile,
                  authRepository: _authRepository,
                ),
              AuthUserRole.manager => ManagerShell(
                  profile: profile,
                  authRepository: _authRepository,
                ),
              AuthUserRole.staff => StaffShell(
                  profile: profile,
                  authRepository: _authRepository,
                ),
            };
          },
        );
      },
    );
  }

  Widget _handleInvalidProfileAndShowMessage({required String message}) {
    if (!_handlingInvalidProfile) {
      _handlingInvalidProfile = true;
      _loginBanner = message;
      _loadingMessage = message;

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _authRepository.signOut();
        if (!mounted) return;
        setState(() {
          _loadingMessage = null;
        });
      });
    }

    return _FullScreenLoader(label: message);
  }
}

class _FullScreenLoader extends StatelessWidget {
  const _FullScreenLoader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(height: 12),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

