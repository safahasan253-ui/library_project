import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/config.dart';
import '../core/session.dart';
import 'home_shell.dart';
import 'login_screen.dart';

/// Decides what the app shows:
///  * logged in (or REQUIRE_LOGIN=false) -> the app ([HomeShell])
///  * otherwise                          -> [LoginScreen]
///
/// [AuthController.login] fills the session and this gate switches to the app
/// by itself; logout (or an expired token) clears it and the gate switches
/// back to the login screen. Nobody navigates by hand.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<SessionProvider>().isLoggedIn;
    if (!AppConfig.requireLogin || loggedIn) return const HomeShell();
    return const LoginScreen();
  }
}
