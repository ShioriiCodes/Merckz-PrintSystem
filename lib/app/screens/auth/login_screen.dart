import 'package:flutter/material.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../../auth_gate.dart';

/// Login screen (UI only). Demo role selector for Manager / Staff routing.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'user@shop.com');
  final _passwordController = TextEditingController(text: '••••••••');
  AppRole _demoRole = AppRole.staff;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    if (_formKey.currentState?.validate() ?? false) {
      AppAuthState.login(
        email: _emailController.text.trim(),
        role: _demoRole,
      );
      // AuthGate listens to AppAuthState and will rebuild.
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Merckz Print System',
      resizeToAvoidBottomInset: true,
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),
                Text(
                  'Sign in',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'Enter email',
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email is required';
                    if (!v.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter password',
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _login(),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password is required';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                PrimaryButton(label: 'Login', onPressed: _login),
                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Demo: Select role (UI testing only)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<AppRole>(
                        title: const Text('Manager'),
                        value: AppRole.manager,
                        groupValue: _demoRole,
                        onChanged: (v) {
                          if (v != null) setState(() => _demoRole = v);
                        },
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<AppRole>(
                        title: const Text('Staff'),
                        value: AppRole.staff,
                        groupValue: _demoRole,
                        onChanged: (v) {
                          if (v != null) setState(() => _demoRole = v);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
