import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_database.dart';
import '../../data/local_auth_repository.dart';
import '../../domain/app_user.dart';
import '../../domain/auth_repository.dart';
import '../../domain/user_role.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return LocalAuthRepository(database: ref.watch(appDatabaseProvider));
});

class SelectedRoleNotifier extends Notifier<UserRole?> {
  @override
  UserRole? build() => null;

  void select(UserRole? role) => state = role;
}

final selectedRoleProvider = NotifierProvider<SelectedRoleNotifier, UserRole?>(
  SelectedRoleNotifier.new,
);

class AuthState {
  const AuthState({
    this.isInitializing = true,
    this.user,
  });

  final bool isInitializing;
  final AppUser? user;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    bool? isInitializing,
    AppUser? user,
    bool clearUser = false,
  }) {
    return AuthState(
      isInitializing: isInitializing ?? this.isInitializing,
      user: clearUser ? null : (user ?? this.user),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    _init();
    return const AuthState();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> _init() async {
    await _repository.initialize();
    final user = await _repository.getCurrentUser();
    state = AuthState(isInitializing: false, user: user);
  }

  Future<void> login({
    required String email,
    required String password,
    required UserRole expectedRole,
  }) async {
    final user = await _repository.login(
      email: email,
      password: password,
      expectedRole: expectedRole,
    );
    state = AuthState(isInitializing: false, user: user);
  }

  Future<void> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    await _repository.register(
      fullName: fullName,
      phone: phone,
      email: email,
      password: password,
      role: role,
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(isInitializing: false, user: null);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
