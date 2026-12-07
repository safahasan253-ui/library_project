class User {
  final String id;
  final String name;
  final String phoneNumber;
  final String role;

  const User({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.role,
  });

  bool get isOwner => role == 'owner';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      name: json['name'] as String? ?? '',
      phoneNumber: json['phone'] as String? ?? '',
      role: json['role'] as String? ?? 'borrower',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phoneNumber,
      'role': role,
    };
  }

  User copyWith({
    String? name,
    String? phoneNumber,
    String? role,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
    );
  }
}
