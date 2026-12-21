import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../core/session.dart';
import '../core/theme.dart';
import 'edit_profile_screen.dart';
import 'recieved_orders.dart';

/// Profile tab of [HomeShell]. Everything shown here comes from
/// [SessionProvider], so an edit or a logout shows up everywhere immediately.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loggingOut = false;

  void _editProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
  }

  Future<void> _logout() async {
    if (_loggingOut) return;
    final auth = context.read<AuthController>();
    setState(() => _loggingOut = true);
    // After this, AuthGate swaps the whole app for the login screen.
    await auth.logout();
    // Only reached if the gate did not replace this screen (REQUIRE_LOGIN=false).
    if (mounted) setState(() => _loggingOut = false);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildProfileImage(String? imagePath) {
    final hasImage = imagePath != null && File(imagePath).existsSync();
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          width: 146,
          height: 146,
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(
            color: AppColors.paleGreen,
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: hasImage
                ? Image.file(File(imagePath!), width: 136, height: 136, fit: BoxFit.cover)
                : Container(
                    color: AppColors.mediumGreen,
                    child: const Icon(Icons.person_rounded, color: Colors.white, size: 85),
                  ),
          ),
        ),
        InkWell(
          onTap: _editProfile,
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
            child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 21),
          ),
        ),
      ],
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            SizedBox(width: 35, child: Icon(icon, color: AppColors.paleGreen, size: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.hint, size: 15),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final user = session.user;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        children: [
          const SizedBox(height: 24),
          _buildProfileImage(session.avatarPath),
          const SizedBox(height: 18),
          Text(
            session.userName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            user?.email ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.darkGreen, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            user?.phoneNumber ?? '',
            style: const TextStyle(color: AppColors.darkGreen, fontSize: 14),
          ),
          const SizedBox(height: 28),
          const Divider(color: AppColors.hint),
          _menuItem(
            icon: Icons.account_circle_outlined,
            title: 'My Account',
            onTap: _editProfile,
          ),
          _menuItem(
            icon: Icons.card_membership_outlined,
            title: 'Subscription',
            onTap: () => _showMessage('Subscription will be available soon.'),
          ),
          _menuItem(
            icon: Icons.translate_rounded,
            title: 'Language',
            onTap: () => _showMessage('Language settings will be available soon.'),
          ),
          _menuItem(
            icon: Icons.support_agent_rounded,
            title: 'Help & Support',
            onTap: () => _showMessage('Help & Support will be available soon.'),
          ),
          _menuItem(
            icon: Icons.verified_user_outlined,
            title: 'Privacy Policy',
            onTap: () => _showMessage('Privacy Policy will be available soon.'),
          ),
          _menuItem(
            icon: Icons.info_outline_rounded,
            title: 'Suggestions',
            onTap: () => _showMessage('Suggestions will be available soon.'),
          ),
          _menuItem(
            icon: Icons.receipt_long_outlined,
            title: 'Received Orders',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReceivedOrdersPage()),
            ),
          ),
          _menuItem(icon: Icons.logout_rounded, title: 'Logout', onTap: _logout),
          const SizedBox(height: 25),
        ],
      ),
    );
  }
}
