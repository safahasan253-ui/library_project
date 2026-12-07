import '../models/user.dart';

/// Demo-only authentication service.
///
/// Replace the method bodies with HTTP requests when the backend API is ready.
/// This in-memory implementation is for testing the UI only.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final Map<String, Map<String, String>> _demoAccounts = {};
  User? _currentUser;
  int _nextId = 1;

  User? get currentUser => _currentUser;

  Future<User> register({
    required String name,
    required String phoneNumber,
    required String password,
    required String role,
  }) async {
    final phone = phoneNumber.trim();

    if (_demoAccounts.containsKey(phone)) {
      throw Exception('هذا الرقم مسجل مسبقاً');
    }

    final user = User(
      id: (_nextId++).toString(),
      name: name.trim(),
      phoneNumber: phone,
      role: role,
    );

    _demoAccounts[phone] = {
      'password': password,
      'name': user.name,
      'role': user.role,
      'id': user.id,
    };
    _currentUser = user;
    return user;
  }

  Future<User> login({
    required String phoneNumber,
    required String password,
  }) async {
    final phone = phoneNumber.trim();
    final account = _demoAccounts[phone];

    if (account == null || account['password'] != password) {
      throw Exception('رقم الموبايل أو كلمة المرور غير صحيحة');
    }

    _currentUser = User(
      id: account['id']!,
      name: account['name']!,
      phoneNumber: phone,
      role: account['role']!,
    );
    return _currentUser!;
  }

  Future<void> updateProfile({
    required String name,
  }) async {
    final user = _currentUser;
    if (user == null) {
      throw Exception('لا يوجد مستخدم مسجل الدخول');
    }

    _currentUser = user.copyWith(name: name.trim());
    final account = _demoAccounts[user.phoneNumber];
    if (account != null) {
      account['name'] = name.trim();
    }
  }

  Future<void> logout() async {
    _currentUser = null;
  }
}
