import 'package:flutter/material.dart';
import '../models/user.dart';

enum UserRole { owner, borrower }

/// Single source of truth for "who is logged in".
///
/// Only [AuthController] changes it (sign in, profile edit, sign out).
/// Everything else (owner/borrower tabs, greeting, profile) just reads it.
class SessionProvider extends ChangeNotifier {
  User? user;
  String? token;

  /// Local path of the profile photo picked on this device (not uploaded).
  String? avatarPath;

  bool get isLoggedIn => token != null && token!.isNotEmpty;
  UserRole get role => (user?.isOwner ?? false) ? UserRole.owner : UserRole.borrower;
  bool get isOwner => role == UserRole.owner;
  String get userName => (user != null && user!.name.trim().isNotEmpty) ? user!.name : 'Reader';

  void signIn({required String token, required User user, String? avatarPath}) {
    this.token = token;
    this.user = user;
    this.avatarPath = avatarPath;
    notifyListeners();
  }

  void updateUser(User updated, {String? avatarPath}) {
    user = updated;
    this.avatarPath = avatarPath;
    notifyListeners();
  }

  void signOut() {
    token = null;
    user = null;
    avatarPath = null;
    notifyListeners();
  }
}
