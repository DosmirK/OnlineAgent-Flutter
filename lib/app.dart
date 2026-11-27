import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/screens/auth_gate.dart';

class OnlineAgentApp extends StatelessWidget {
  const OnlineAgentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OnlineAgent',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.light,
      themeMode: ThemeMode.light,

      home: const AuthGate(),
    );
  }
}