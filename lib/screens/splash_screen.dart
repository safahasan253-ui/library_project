import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import 'auth_gate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  /// Waits for the splash time AND restores a saved login, then hands over to
  /// [AuthGate], which shows either the login screen or the app.
  Future<void> _start() async {
    final auth = context.read<AuthController>();
    final navigator = Navigator.of(context);
    try {
      await Future.wait([
        Future<void>.delayed(const Duration(seconds: 4)),
        auth.restoreSession(),
      ]);
    } catch (_) {
      // A broken saved login just means: show the login screen.
    }
    if (!mounted) return;
    navigator.pushReplacement(MaterialPageRoute(builder: (_) => const AuthGate()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Splash background image
          Image.asset(
            'assets/images/booknest_splash.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              debugPrint('Splash image error: $error');

              return const ColoredBox(
                color: Color(0xFF173B2D),
                child: Center(
                  child: Text(
                    'BookNest',
                    style: TextStyle(
                      color: Color(0xFFF5E8CC),
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),

          // Real animated loading indicator
          Positioned(
            left: 0,
            right: 0,
            bottom: 65,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Preparing your library...',
                    style: TextStyle(
                      color: Color(0xFFF5E8CC),
                      fontSize: 15,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const SizedBox(
                    width: 30,
                    height: 30,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF5E8CC)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
