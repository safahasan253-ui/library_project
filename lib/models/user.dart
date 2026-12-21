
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
      name: json['name']?.toString() ?? '',
      phoneNumber: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'borrower',
      isEmailVerified: json['email_verified_at'] != null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phoneNumber,
      'email': email,
      'role': role,
      'email_verified_at':
          isEmailVerified ? 'verified' : null,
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
      isEmailVerified:
          isEmailVerified ?? this.isEmailVerified,
    );
  }
}
