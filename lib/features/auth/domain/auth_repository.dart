import 'app_user.dart';
import 'user_role.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract class AuthRepository {
  Future<void> initialize();

  Future<AppUser?> getCurrentUser();

  Future<AppUser> login({
    required String email,
    required String password,
    required UserRole expectedRole,
  });

  Future<void> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required UserRole role,
  });

  Future<void> logout();
}
