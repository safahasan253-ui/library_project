
import '../models/user.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final Map<String, Map<String, String>> _demoAccounts = {};
  final Map<String, Map<String, String>> _pendingAccounts = {};

  User? _currentUser;
  int _nextId = 1;

  static const String demoOtp = '123456';

  User? get currentUser => _currentUser;

  Future<void> register({
    required String name,
    required String phoneNumber,
    required String email,
    required String password,
    required String role,
  }) async {
    final phone = phoneNumber.trim();
    final userEmail = email.trim().toLowerCase();

    if (_demoAccounts.containsKey(phone) ||
        _pendingAccounts.values.any(
              (account) => account['phone'] == phone,
        )) {
      throw Exception('This phone number is already registered');
    }

    if (_demoAccounts.values.any(
          (account) => account['email'] == userEmail,
    ) ||
        _pendingAccounts.containsKey(userEmail)) {
      throw Exception('This email is already registered');
    }

    _pendingAccounts[userEmail] = {
      'id': (_nextId++).toString(),
      'name': name.trim(),
      'phone': phone,
      'email': userEmail,
      'password': password,
      'role': role,
    };
  }

  Future<void> verifyEmail({
    required String email,
    required String otp,
  }) async {
    final userEmail = email.trim().toLowerCase();
    final account = _pendingAccounts[userEmail];

    if (account == null) {
      throw Exception('Registration information was not found');
    }

    if (otp.trim() != demoOtp) {
      throw Exception('Incorrect verification code');
    }

    _demoAccounts[account['phone']!] = {
      'id': account['id']!,
      'name': account['name']!,
      'phone': account['phone']!,
      'email': account['email']!,
      'password': account['password']!,
      'role': account['role']!,
      'verified': 'true',
    };

    _pendingAccounts.remove(userEmail);
  }

  Future<void> resendOtp({required String email}) async {
    final userEmail = email.trim().toLowerCase();

    if (!_pendingAccounts.containsKey(userEmail)) {
      throw Exception('Registration information was not found');
    }

    // Demo only: the OTP is always 123456.
    // The real backend will send a new code by email.
  }

  Future<User> login({
    required String phoneNumber,
    required String password,
  }) async {
    final phone = phoneNumber.trim();
    final account = _demoAccounts[phone];

    if (account == null || account['password'] != password) {
      throw Exception('Mobile number or password is incorrect');
    }

    if (account['verified'] != 'true') {
      throw Exception('Please verify your email before logging in');
    }

    _currentUser = User(
      id: account['id']!,
      name: account['name']!,
      phoneNumber: phone,
      email: account['email']!,
      role: account['role']!,
      isEmailVerified: true,
    );

    return _currentUser!;
  }

  Future<void> updateProfile({required String name}) async {
    final user = _currentUser;

    if (user == null) {
      throw Exception('No logged-in user');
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
