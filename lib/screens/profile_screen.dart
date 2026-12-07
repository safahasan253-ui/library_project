
import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});

  final User user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authController = AuthController();

  late User _user;
  int _selectedIndex = 3;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }

  Future<void> _editProfile() async {
    final updatedUser = await Navigator.push<User>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(user: _user),
      ),
    );

    if (updatedUser != null && mounted) {
      setState(() {
        _user = updatedUser;
      });
    }
  }

  Future<void> _logout() async {
    await _authController.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 35,
              child: Icon(
                icon,
                color: AppTheme.paleGreen,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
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
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.lightGreen,
              AppTheme.mediumGreen,
              AppTheme.mainGreen,
              AppTheme.deepGreen,
            ],
            stops: [0.0, 0.35, 0.68, 1.0],
          ),
        ),

        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 38),
              child: Column(
                children: [
                  const SizedBox(height: 65),

                  // Profile picture
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 73,
                        backgroundColor: AppTheme.paleGreen,
                        child: const CircleAvatar(
                          radius: 69,
                          backgroundColor: AppTheme.mediumGreen,
                          child: Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 82,
                          ),
                        ),
                      ),

                      InkWell(
                        onTap: _editProfile,
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: AppTheme.deepGreen,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                            size: 23,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  // Account menu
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
      ),

      // Bottom navigation bar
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
