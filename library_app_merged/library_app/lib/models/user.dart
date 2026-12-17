
class User {
  final String id;
  final String name;
  final String phoneNumber;
  final String email;
  final String role;
  final bool isEmailVerified;

  const User({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.email,
    required this.role,
    this.isEmailVerified = false,
  });

  bool get isOwner => role == 'owner';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      name: json['name'] as String? ?? '',
      phoneNumber: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'borrower',
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phoneNumber,
      'email': email,
      'role': role,
      'isEmailVerified': isEmailVerified,
    };
  }

  User copyWith({
    String? name,
    String? phoneNumber,
    String? email,
    String? role,
    bool? isEmailVerified,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      role: role ?? this.role,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
    );
  }
}

