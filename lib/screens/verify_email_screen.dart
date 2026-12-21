import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../core/config.dart';
import '../services/api_client.dart';
import '../services/mock_auth_service.dart';
import '../validators/auth_validator.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, required this.email});

  final String email;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();

  bool _isLoading = false;
  bool _isResending = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthController>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _isLoading = true);
    try {
      await auth.verifyEmail(email: widget.email, otp: _otpController.text);
      messenger.showSnackBar(const SnackBar(content: Text('Email verified. You can log in now.')));
      // Back to the first route, which is the login screen shown by AuthGate.
      navigator.popUntil((route) => route.isFirst);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resendCode() async {
    final auth = context.read<AuthController>();
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _isResending = true);
    try {
      await auth.resendOtp(email: widget.email);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            AppConfig.useMock
                ? 'Demo mode: the code is ${MockAuthService.demoCode}'
                : 'A new code has been sent.',
          ),
        ),
      );
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Verify Email',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.mark_email_read_rounded, size: 80, color: Colors.white),
            const SizedBox(height: 22),
            const Text(
              'Verify Your Email',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            const Text(
              'Enter the 6-digit verification code sent to:',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFDCE8E0)),
            ),
            const SizedBox(height: 8),
            Text(
              widget.email,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 28),
            CustomTextField(
              label: 'Verification Code',
              hint: 'Enter 6-digit code',
              icon: Icons.pin_outlined,
              controller: _otpController,
              keyboardType: TextInputType.number,
              validator: AuthValidator.validateOtp,
            ),
            const SizedBox(height: 24),
            CustomButton(text: 'Verify Email', isLoading: _isLoading, onPressed: _verify),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _isResending ? null : _resendCode,
              child: _isResending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Resend Code',
                      style: TextStyle(
                        color: Colors.white,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.white,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
