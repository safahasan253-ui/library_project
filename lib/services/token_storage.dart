import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user.dart';

/// Keeps the login token and the signed-in user on the device, so the app
/// can sign the user back in after a restart.
class TokenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';
  static const _avatarKey = 'auth_avatar';

  static Future<void> saveToken(String token) => _storage.write(key: _tokenKey, value: token);

  static Future<String?> getToken() => _storage.read(key: _tokenKey);

  static Future<void> saveUser(User user) =>
      _storage.write(key: _userKey, value: jsonEncode(user.toJson()));

  static Future<User?> getUser() async {
    final raw = await _storage.read(key: _userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return User.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveAvatar(String? path) => (path == null || path.isEmpty)
      ? _storage.delete(key: _avatarKey)
      : _storage.write(key: _avatarKey, value: path);

  static Future<String?> getAvatar() => _storage.read(key: _avatarKey);

  static Future<void> clear() async {
    await _storage.delete(key: _avatarKey);
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}
