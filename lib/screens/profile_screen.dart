
import 'dart:io';

import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'package:library_auth_complete/screens/recieved_orders.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});

  final User user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authController = AuthController();

  late String _name;
  late String _email;
  late String _phone;

  String? _imagePath;
  String? _localPassword;

  int _selectedIndex = 3;

  @override
  void initState() {
    super.initState();

    _name = widget.user.name;
    _email = widget.user.email;
    _phone = widget.user.phoneNumber;
  }

  Future<void> _editProfile() async {
    final result = await Navigator.push<ProfileEditResult>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          user: widget.user,
          name: _name,
          email: _email,
          phone: _phone,
          imagePath: _imagePath,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _name = result.name;
        _email = result.email;
        _phone = result.phone;
        _imagePath = result.imagePath;

        if (result.password != null && result.password!.isNotEmpty) {
          _localPassword = result.password;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
        ),
      );
    }
  }

  Future<void> _logout() async {
    try {
      await _authController.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildProfileImage() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          width: 146,
          height: 146,
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(
            color: AppTheme.paleGreen,
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: _imagePath != null
                ? Image.file(
                    File(_imagePath!),
                    width: 136,
                    height: 136,
                    fit: BoxFit.cover,
                  )
                : Container(
                    color: AppTheme.mediumGreen,
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 85,
                    ),
                  ),
          ),
        ),

        InkWell(
          onTap: _editProfile,
          borderRadius: BorderRadius.circular(30),
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: const BoxDecoration(
              color: AppTheme.deepGreen,
              shape: BoxShape.circle,
              border: Border.fromBorderSide(
                BorderSide(
                  color: AppTheme.paleGreen,
                  width: 2,
                ),
              ),
            ),
            child: const Icon(
              Icons.camera_alt_rounded,
              color: Colors.white,
              size: 21,
            ),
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
            SizedBox(
              width: 35,
              child: Icon(
                icon,
                color: AppTheme.paleGreen,
                size: 22,
              ),
            ),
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
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppTheme.textGrey,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }

  void _onNavigationTap(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index != 3) {
      _showMessage('This page will be available soon.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepGreen,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              children: [
                const SizedBox(height: 45),

                _buildProfileImage(),

                const SizedBox(height: 20),

                Text(
                  _name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  _email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.textGrey,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  _phone,
                  style: const TextStyle(
                    color: AppTheme.textGrey,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 35),

                const Divider(color: AppTheme.textGrey),

                _menuItem(
                  icon: Icons.account_circle_outlined,
                  title: 'My Account',
                  onTap: _editProfile,
                ),

                _menuItem(
                  icon: Icons.card_membership_outlined,
                  title: 'Subscription',
                  onTap: () => _showMessage(
                    'Subscription will be available soon.',
                  ),
                ),

                _menuItem(
                  icon: Icons.translate_rounded,
                  title: 'Language',
                  onTap: () => _showMessage(
                    'Language settings will be available soon.',
                  ),
                ),

                _menuItem(
                  icon: Icons.support_agent_rounded,
                  title: 'Help & Support',
                  onTap: () => _showMessage(
                    'Help & Support will be available soon.',
                  ),
                ),

                _menuItem(
                  icon: Icons.verified_user_outlined,
                  title: 'Privacy Policy',
                  onTap: () => _showMessage(
                    'Privacy Policy will be available soon.',
                  ),
                ),

                _menuItem(
                  icon: Icons.info_outline_rounded,
                  title: 'Suggestions',
                  onTap: () => _showMessage(
                    'Suggestions will be available soon.',
                  ),
                ),
                
_menuItem(
  icon: Icons.receipt_long_outlined,
  title: 'Received Orders',
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ReceivedOrdersPage(),
      ),
    );
  },
),
                
                _menuItem(
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  onTap: _logout,
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavigationTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.lightGrey,
        selectedItemColor: AppTheme.deepGreen,
        unselectedItemColor: AppTheme.mediumGreen,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Categories',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_border_rounded),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle_outlined),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
