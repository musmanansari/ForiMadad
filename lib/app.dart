import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/screens/auth_gate.dart';

class ForiMadadApp extends StatelessWidget {
  const ForiMadadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ForiMadad',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}
