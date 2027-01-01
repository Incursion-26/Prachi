import 'package:bcrypt/bcrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import '../domain/user_role.dart';
import 'app_database.dart';

abstract class SessionStorage {
  Future<void> saveUserId(int userId);
  Future<int?> readUserId();
  Future<void> clear();
}

class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const _userIdKey = 'auth_user_id';
  final FlutterSecureStorage _storage;

  @override
  Future<void> saveUserId(int userId) async {
    await _storage.write(key: _userIdKey, value: userId.toString());
  }

  @override
  Future<int?> readUserId() async {
    final raw = await _storage.read(key: _userIdKey);
    if (raw == null) return null;
    return int.tryParse(raw);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _userIdKey);
  }
}

class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository({
    required AppDatabase database,
    SessionStorage? sessionStorage,
  })  : _db = database,
        _session = sessionStorage ?? SecureSessionStorage();

  final AppDatabase _db;
  final SessionStorage _session;

  @override
  Future<void> initialize() async {
    await _db.seedDemoAccountsIfNeeded();
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    final userId = await _session.readUserId();
    if (userId == null) return null;
    final row = await _db.findUserById(userId);
    if (row == null) {
      await _session.clear();
      return null;
    }
    return _mapUser(row);
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
    required UserRole expectedRole,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final row = await _db.findUserByEmail(normalizedEmail);
    if (row == null) {
      throw const AuthException('Wrong email or password.');
    }

    final passwordMatches = BCrypt.checkpw(password, row.passwordHash);
    if (!passwordMatches) {
      throw const AuthException('Wrong email or password.');
    }

    final actualRole = UserRole.fromId(row.role);
    if (actualRole != expectedRole) {
      throw AuthException(
        'This account belongs to ${actualRole.label}, not ${expectedRole.label}.',
      );
    }

    await _session.saveUserId(row.id);
    return _mapUser(row);
  }

  @override
  Future<void> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await _db.findUserByEmail(normalizedEmail);
    if (existing != null) {
      throw const AuthException('An account with this email already exists.');
    }

    final hash = BCrypt.hashpw(password, BCrypt.gensalt());
    await _db.insertUser(
      fullName: fullName,
      phone: phone,
      email: normalizedEmail,
      passwordHash: hash,
      role: role.id,
    );
  }

  @override
  Future<void> logout() async {
    await _session.clear();
  }

  AppUser _mapUser(User row) {
    return AppUser(
      id: row.id,
      fullName: row.fullName,
      phone: row.phone,
      email: row.email,
      role: UserRole.fromId(row.role),
    );
  }
}
