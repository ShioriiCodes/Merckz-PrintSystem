import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'app/auth_gate.dart';

void main() {
  runApp(const MerckzPrintApp());
}

class MerckzPrintApp extends StatelessWidget {
  const MerckzPrintApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Merckz Print System',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}
