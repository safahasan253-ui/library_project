import 'package:flutter/material.dart';

/// Single source of truth for "who is logged in".
///
/// Frontend 1 (auth) only needs to call [signIn] after a successful login
/// and [signOut] on logout - everything else (token on every API request,
/// owner/borrower screens, reloading favorites) reacts automatically.
enum UserRole { owner, borrower }

class SessionProvider extends ChangeNotifier {
  UserRole role = UserRole.borrower;
  String userName = 'Reader';
  String? token;

  bool get isLoggedIn => token != null && token!.isNotEmpty;
  bool get isOwner => role == UserRole.owner;

  /// Call this with the data from the login response (Sanctum token, name, role).
  void signIn({required String token, required String name, required UserRole role}) {
    this.token = token;
    userName = name;
    this.role = role;
    notifyListeners();
  }

  void signOut() {
    token = null;
    userName = 'Reader';
    role = UserRole.borrower;
    notifyListeners();
  }

  void setName(String name) {
    userName = name;
    notifyListeners();
  }

  /// Demo only (Profile screen): preview the library-owner screens.
  void setRole(UserRole r) {
    role = r;
    notifyListeners();
  }
}
