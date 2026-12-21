import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../core/theme.dart';
import '../services/api_client.dart';
import '../validators/auth_validator.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'verify_email_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _selectedRole = 'borrower';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthController>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final email = _emailController.text.trim();

    setState(() => _isLoading = true);
    try {
      await auth.register(
        name: _nameController.text,
        phoneNumber: _phoneController.text,
        email: email,
        password: _passwordController.text,
        role: _selectedRole,
      );
      if (!mounted) return;
      navigator.push(MaterialPageRoute(builder: (_) => VerifyEmailScreen(email: email)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create Account',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: Icon(Icons.menu_book_rounded, size: 72, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              'Join our library',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            CustomTextField(
              label: 'Full Name',
              hint: 'Enter your full name',
              icon: Icons.person_outline,
              controller: _nameController,
              validator: AuthValidator.validateName,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Phone Number',
              hint: 'Example: 09xxxxxxxx',
              icon: Icons.phone_outlined,
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              validator: AuthValidator.validatePhone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Email Address',
              hint: 'Enter your email',
              icon: Icons.mail_outline,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: AuthValidator.validateEmail,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Password',
              hint: 'At least 6 characters',
              icon: Icons.lock_outline,
              controller: _passwordController,
              obscureText: true,
              validator: AuthValidator.validatePassword,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Confirm Password',
              hint: 'Re-enter your password',
              icon: Icons.lock_outline,
              controller: _confirmPasswordController,
              obscureText: true,
              validator: (value) => AuthValidator.validateConfirmPassword(
                value,
                _passwordController.text,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedRole,
              isExpanded: true,
              dropdownColor: AppColors.mainGreen,
              iconEnabledColor: Colors.white,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: lightField('Account type', icon: Icons.badge_outlined),
              items: const [
                DropdownMenuItem(value: 'borrower', child: Text('Borrower')),
                DropdownMenuItem(value: 'owner', child: Text('Library Owner')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _selectedRole = value);
              },
            ),
            const SizedBox(height: 26),
            CustomButton(text: 'Create Account', isLoading: _isLoading, onPressed: _register),
          ],
        ),
      ),
    );
  }
}
