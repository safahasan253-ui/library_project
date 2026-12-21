import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../services/api_client.dart';
import '../validators/auth_validator.dart';
import '../widgets/common.dart';

/// Edits the signed-in user. Reads its starting values from [SessionProvider]
/// and saves through [AuthController], so no data is passed in or out.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  String? _imagePath;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionProvider>();
    final user = session.user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phoneNumber ?? '');
    _imagePath = session.avatarPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1000,
      );
      if (image != null && mounted) setState(() => _imagePath = image.path);
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not select the image.')));
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthController>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final password = _passwordController.text.trim();

    setState(() => _saving = true);
    try {
      await auth.updateProfile(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        imagePath: _imagePath,
        password: password.isEmpty ? null : password,
      );
      messenger.showSnackBar(const SnackBar(content: Text('Profile updated successfully!')));
      navigator.pop();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      cursorColor: Colors.white,
      decoration: lightField(label, icon: icon, hint: hint, suffixIcon: suffixIcon),
    );
  }

  Widget _eye(bool shown, VoidCallback onTap) => IconButton(
        onPressed: onTap,
        icon: Icon(
          shown ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: AppColors.paleGreen,
        ),
      );

  Widget _buildImagePicker() {
    final hasImage = _imagePath != null && File(_imagePath!).existsSync();
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              width: 125,
              height: 125,
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppColors.paleGreen,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: hasImage
                    ? Image.file(File(_imagePath!), fit: BoxFit.cover, width: 117, height: 117)
                    : Container(
                        color: AppColors.mediumGreen,
                        child: const Icon(Icons.person_rounded, color: Colors.white, size: 75),
                      ),
              ),
            ),
            InkWell(
              onTap: _pickImage,
              borderRadius: BorderRadius.circular(30),
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: const BoxDecoration(
                  color: AppColors.deepGreen,
                  shape: BoxShape.circle,
                  border: Border.fromBorderSide(
                    BorderSide(color: AppColors.paleGreen, width: 2),
                  ),
                ),
                child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: _pickImage,
          icon: const Icon(Icons.photo_library_outlined, color: AppColors.paleGreen),
          label: const Text(
            'Change profile photo',
            style: TextStyle(color: AppColors.paleGreen, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      compact: true,
      title: 'Edit Profile',
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildImagePicker(),
                  const SizedBox(height: 30),
                  const Text(
                    'Personal Information',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 18),
                  _field(
                    label: 'Full Name',
                    hint: 'Enter your full name',
                    icon: Icons.person_outline_rounded,
                    controller: _nameController,
                    validator: AuthValidator.validateName,
                  ),
                  const SizedBox(height: 18),
                  _field(
                    label: 'Email Address',
                    hint: 'Enter your email',
                    icon: Icons.email_outlined,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: AuthValidator.validateEmail,
                  ),
                  const SizedBox(height: 18),
                  _field(
                    label: 'Phone Number',
                    hint: 'Enter your phone number',
                    icon: Icons.phone_outlined,
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: AuthValidator.validatePhone,
                  ),
                  const SizedBox(height: 30),
                  const Divider(color: AppColors.hint),
                  const SizedBox(height: 18),
                  const Text(
                    'Change Password',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Leave these fields empty if you do not want to change your password.',
                    style: TextStyle(color: AppColors.hint, fontSize: 13),
                  ),
                  const SizedBox(height: 18),
                  _field(
                    label: 'New Password',
                    hint: 'Enter your new password',
                    icon: Icons.lock_outline_rounded,
                    controller: _passwordController,
                    obscureText: !_showPassword,
                    suffixIcon: _eye(_showPassword, () => setState(() => _showPassword = !_showPassword)),
                    validator: (value) {
                      if (value == null || value.isEmpty) return null;
                      return AuthValidator.validatePassword(value);
                    },
                  ),
                  const SizedBox(height: 18),
                  _field(
                    label: 'Confirm New Password',
                    hint: 'Confirm your new password',
                    icon: Icons.lock_reset_rounded,
                    controller: _confirmPasswordController,
                    obscureText: !_showConfirmPassword,
                    suffixIcon: _eye(
                      _showConfirmPassword,
                      () => setState(() => _showConfirmPassword = !_showConfirmPassword),
                    ),
                    validator: (value) {
                      if (_passwordController.text.isEmpty) {
                        return (value != null && value.isNotEmpty)
                            ? 'Enter the new password first'
                            : null;
                      }
                      return AuthValidator.validateConfirmPassword(value, _passwordController.text);
                    },
                  ),
                  const SizedBox(height: 32),
                  WhiteButton(label: 'Save Changes', loading: _saving, onPressed: _saveChanges),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
