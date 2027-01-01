import 'user_role.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.role,
  });

  final int id;
  final String fullName;
  final String phone;
  final String email;
  final UserRole role;
}
