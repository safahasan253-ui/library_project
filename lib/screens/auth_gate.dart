import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/config.dart';
import '../core/session.dart';
import 'home_shell.dart';
import 'login_screen.dart';

/// Decides what the app shows first:
///  * logged in (or REQUIRE_LOGIN=false) -> the app ([HomeShell])
///  * otherwise                          -> [LoginScreen]
///
/// LoginScreen calls `SessionProvider.signIn(...)` on success and this gate
/// switches to the home screen by itself. Logout = `SessionProvider.signOut()`.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<SessionProvider>().isLoggedIn;
    if (!AppConfig.requireLogin || loggedIn) return const HomeShell();
    return const LoginScreen();
  }
}
