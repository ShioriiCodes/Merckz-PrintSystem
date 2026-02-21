import 'dart:math';

import 'package:flutter/material.dart';

import '../../../data/services/admin_user_provisioning_service.dart';
import '../../../domain/models/auth_user_profile.dart';

class CreateUserScreen extends StatefulWidget {
  CreateUserScreen({
    super.key,
    required this.adminProfile,
    AdminUserProvisioningService? provisioningService,
  }) : _provisioningService =
            provisioningService ?? AdminUserProvisioningService();

  final AuthUserProfile adminProfile;
  final AdminUserProvisioningService _provisioningService;

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _branchIdCtrl = TextEditingController();

  String _role = 'manager'; // manager | staff
  bool _isActive = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _branchIdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.adminProfile.isAdmin && widget.adminProfile.isActive;

    return Scaffold(
      appBar: AppBar(title: const Text('Create User')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: !isAdmin
                    ? _ForbiddenCard(
                        message:
                            'Admin access required. Please sign in with an active admin account.',
                      )
                    : Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Create a new staff account',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'This will create a Firebase Auth user and a Firestore document at users/{uid}.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _fullNameCtrl,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Full name',
                              ),
                              validator: (v) {
                                if ((v ?? '').trim().isEmpty) {
                                  return 'Full name is required.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                              ),
                              validator: (v) {
                                final s = (v ?? '').trim();
                                if (s.isEmpty) return 'Email is required.';
                                if (!s.contains('@')) return 'Enter a valid email.';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _passwordCtrl,
                                    textInputAction: TextInputAction.next,
                                    obscureText: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Temporary password (optional)',
                                      helperText:
                                          'Leave blank to auto-generate.',
                                    ),
                                    validator: (v) {
                                      final s = (v ?? '').trim();
                                      if (s.isEmpty) return null; // auto-generate
                                      if (s.length < 8) {
                                        return 'Use at least 8 characters.';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: IconButton(
                                    tooltip: 'Generate',
                                    onPressed: _loading ? null : _generatePassword,
                                    icon: const Icon(Icons.refresh_rounded),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _role,
                              decoration: const InputDecoration(
                                labelText: 'Role',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'manager',
                                  child: Text('Manager'),
                                ),
                                DropdownMenuItem(
                                  value: 'staff',
                                  child: Text('Staff'),
                                ),
                              ],
                              onChanged: _loading
                                  ? null
                                  : (v) => setState(() => _role = v ?? _role),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _branchIdCtrl,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Branch ID',
                              ),
                              validator: (v) {
                                if ((v ?? '').trim().isEmpty) {
                                  return 'Branch ID is required.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                            SwitchListTile(
                              value: _isActive,
                              onChanged: _loading
                                  ? null
                                  : (v) => setState(() => _isActive = v),
                              title: const Text('Active'),
                              contentPadding: EdgeInsets.zero,
                            ),
                            const SizedBox(height: 12),
                            if (_error != null) ...[
                              _ErrorText(_error!),
                              const SizedBox(height: 12),
                            ],
                            FilledButton(
                              onPressed: _loading ? null : _submit,
                              child: _loading
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Create user'),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _generatePassword() {
    // Keep it simple + copy-friendly; server will enforce if needed.
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';
    final rnd = Random.secure();
    final pass = List.generate(12, (_) => chars[rnd.nextInt(chars.length)]).join();
    setState(() {
      _passwordCtrl.text = pass;
    });
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
    });

    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    setState(() => _loading = true);
    try {
      final req = CreateUserRequest(
        fullName: _fullNameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        tempPassword: _passwordCtrl.text.trim().isEmpty
            ? null
            : _passwordCtrl.text,
        role: _role,
        branchId: _branchIdCtrl.text.trim(),
        isActive: _isActive,
      );

      final res = await widget._provisioningService.createUser(req);
      if (!mounted) return;
      setState(() => _loading = false);

      final shownPassword =
          (req.tempPassword?.trim().isNotEmpty ?? false) ? req.tempPassword : res.tempPassword;

      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('User created'),
          content: SelectableText(
            'UID: ${res.uid}\n'
            'Temporary password: ${shownPassword ?? '(auto-generated; not returned)'}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      _formKey.currentState?.reset();
      _fullNameCtrl.clear();
      _emailCtrl.clear();
      _passwordCtrl.clear();
      _branchIdCtrl.clear();
      setState(() {
        _role = 'manager';
        _isActive = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }
}

class _ForbiddenCard extends StatelessWidget {
  const _ForbiddenCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.lock_outline, color: cs.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: cs.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(Icons.error_outline, color: cs.error),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: cs.error),
          ),
        ),
      ],
    );
  }
}

