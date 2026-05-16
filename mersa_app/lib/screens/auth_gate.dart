import 'package:flutter/material.dart';

import '../core/auth_store.dart';
import 'auth_screen.dart';
import 'main_shell.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  Widget build(BuildContext context) {
    if (AuthStore.isSignedIn) {
      return const MainShell();
    }

    return AuthScreen(onSignedIn: () => setState(() {}));
  }
}
