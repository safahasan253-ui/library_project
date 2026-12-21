import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/config.dart';
import '../core/session.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import 'edit_profile_screen.dart';
import 'my_orders_screen.dart';

/// Profile tab. Account data / logout come from Frontend 1's AuthService.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _soon(BuildContext context, String what) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$what will be available soon.')));
  }

  Future<void> _editAccount(BuildContext context, SessionProvider s) async {
    final user = AuthService.instance.currentUser;
    if (user == null) return _soon(context, 'My Account');
    final updated = await Navigator.push<User>(
      context,
      MaterialPageRoute(builder: (_) => EditProfileScreen(user: user)),
    );
    if (updated != null) s.setName(updated.name);
  }

  Future<void> _logout(BuildContext context, SessionProvider s) async {
    await AuthService.instance.logout();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    s.signOut(); // AuthGate shows the login screen
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SessionProvider>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
      children: [
        Center(
          child: Stack(children: [
            const CircleAvatar(
              radius: 58,
              backgroundColor: Color(0xFFE3E3E3),
              child: Icon(Icons.person, size: 62, color: Color(0xFF9A9A9A)),
            ),
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.edit_outlined, size: 16, color: Colors.black87),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(s.userName,
              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 26),
        _Item(icon: Icons.account_circle_outlined, label: 'My Account', onTap: () => _editAccount(context, s)),
        // Borrowers only: the library owner has no "my orders" list.
        if (!s.isOwner)
          _Item(
            icon: Icons.receipt_long_outlined,
            label: 'My Orders',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
            ),
          ),
        _Item(icon: Icons.card_membership_outlined, label: 'Subscription', onTap: () => _soon(context, 'Subscription')),
        _Item(icon: Icons.translate_rounded, label: 'Language', onTap: () => _soon(context, 'Language settings')),
        _Item(icon: Icons.support_agent_rounded, label: 'Help & Support', onTap: () => _soon(context, 'Help & Support')),
        _Item(icon: Icons.verified_user_outlined, label: 'Privacy Policy', onTap: () => _soon(context, 'Privacy Policy')),
        _Item(icon: Icons.info_outline_rounded, label: 'Suggestions', onTap: () => _soon(context, 'Suggestions')),
        // Demo only (login off): lets you preview the library-owner screens.
        if (!AppConfig.requireLogin)
          _Item(
            icon: Icons.swap_horiz_rounded,
            label: s.isOwner ? 'Role: Library owner (tap to switch)' : 'Role: Borrower (tap to switch)',
            onTap: () => s.setRole(s.isOwner ? UserRole.borrower : UserRole.owner),
          ),
        _Item(icon: Icons.logout_rounded, label: 'Logout', onTap: () => _logout(context, s)),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Text(label,
                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }
}
