import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

import '../controllers/auth_controller.dart';
import '../models/user.dart';
import '../validators/auth_validator.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.user});

  final User user;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _authController = AuthController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.user.name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await _authController.updateProfile(name: _nameController.text);
      final updatedUser = widget.user.copyWith(name: _nameController.text);

      if (!mounted) return;
      Navigator.pop(context, updatedUser);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      Theme(data: AppTheme.lightTheme, child: _buildBody(context));

  Widget _buildBody(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    label: 'name',
                    hint: 'Enter your name',
                    controller: _nameController,
                    validator: AuthValidator.validateName,
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'save changes',
                    isLoading: _isLoading,
                    onPressed: _saveChanges,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
