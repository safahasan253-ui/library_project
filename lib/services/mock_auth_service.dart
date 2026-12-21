import '../models/user.dart';
import 'auth_service.dart';

class _Account {
  _Account(this.user, this.password);
  User user;
  final String password;
}

/// Fake auth backend for demo mode (AppConfig.useMock). Lives in memory only.
///
/// Demo logins (password 123456): borrower 0911111111, owner 0922222222.
/// The email verification code is always 123456.
class MockAuthService implements AuthService {
  static const demoCode = '123456';

  final Map<String, _Account> _byPhone = {
    '0911111111': _Account(
      const User(
        id: '1',
        name: 'Demo Reader',
        phoneNumber: '0911111111',
        email: 'reader@booknest.demo',
        role: 'borrower',
        isEmailVerified: true,
      ),
      '123456',
    ),
    '0922222222': _Account(
      const User(
        id: '2',
        name: 'Demo Owner',
        phoneNumber: '0922222222',
        email: 'owner@booknest.demo',
        role: 'owner',
        isEmailVerified: true,
      ),
      '123456',
    ),
  };
  int _nextId = 100;

  Future<T> _delay<T>(T v) => Future.delayed(const Duration(milliseconds: 400), () => v);

  _Account? _byEmail(String email) {
    final e = email.trim().toLowerCase();
    for (final a in _byPhone.values) {
      if (a.user.email.toLowerCase() == e) return a;
    }
    return null;
  }

  @override
  Future<void> register({
    required String name,
    required String phoneNumber,
    required String email,
    required String password,
    required String role,
  }) async {
    final phone = phoneNumber.trim();
    if (_byPhone.containsKey(phone)) {
      throw Exception('This phone number is already registered.');
    }
    if (_byEmail(email) != null) {
      throw Exception('This email is already registered.');
    }
    _byPhone[phone] = _Account(
      User(
        id: '${_nextId++}',
        name: name.trim(),
        phoneNumber: phone,
        email: email.trim().toLowerCase(),
        role: role,
      ),
      password,
    );
    await _delay(null);
  }

  @override
  Future<void> verifyEmail({required String email, required String otp}) async {
    final acc = _byEmail(email);
    if (acc == null) throw Exception('No account found for this email.');
    if (otp.trim() != demoCode) throw Exception('The verification code is not correct.');
    acc.user = acc.user.copyWith(isEmailVerified: true);
    await _delay(null);
  }

  @override
  Future<void> resendOtp({required String email}) => _delay(null);

  @override
  Future<AuthResult> login({required String phoneNumber, required String password}) async {
    final acc = _byPhone[phoneNumber.trim()];
    if (acc == null || acc.password != password) {
      throw Exception('Wrong phone number or password.');
    }
    if (!acc.user.isEmailVerified) {
      throw Exception('Please verify your email first.');
    }
    return _delay(AuthResult(user: acc.user, token: 'mock-token-${acc.user.id}'));
  }

  @override
  Future<User> updateProfile({
    required User user,
    required String name,
    required String email,
    required String phone,
    String? password,
  }) async {
    final newPhone = phone.trim();
    final newEmail = email.trim().toLowerCase();
    for (final a in _byPhone.values) {
      if (a.user.id == user.id) continue;
      if (a.user.phoneNumber == newPhone) throw Exception('This phone number is already registered.');
      if (a.user.email.toLowerCase() == newEmail) throw Exception('This email is already registered.');
    }
    final updated = user.copyWith(name: name.trim(), email: newEmail, phoneNumber: newPhone);
    _Account? mine;
    String? oldKey;
    _byPhone.forEach((k, a) {
      if (a.user.id == user.id) {
        mine = a;
        oldKey = k;
      }
    });
    if (mine != null) {
      _byPhone.remove(oldKey);
      _byPhone[newPhone] = _Account(
        updated,
        (password != null && password.isNotEmpty) ? password : mine!.password,
      );
    }
    return _delay(updated);
  }

  @override
  Future<void> logout() => _delay(null);
}
