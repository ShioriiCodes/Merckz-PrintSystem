import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'src/app/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const _RootApp());
}

class _RootApp extends StatelessWidget {
  const _RootApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Printing Shop System',
      theme: ThemeData(useMaterial3: true),
      home: const AuthGate(),
    );
  }
}
