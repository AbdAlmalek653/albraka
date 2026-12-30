class AppUser {
  final String id;
  final String name;
  final String phone;
  final String email;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'role': role.name,
  };
}

enum UserRole { passenger, driver, company }

extension UserRoleLabel on UserRole {
  String get arabicLabel => switch (this) {
    UserRole.passenger => 'زبون',
    UserRole.driver => 'سائق باص',
    UserRole.company => 'شركة',
  };
}
