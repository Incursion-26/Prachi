import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_verification_system/features/auth/data/app_database.dart';
import 'package:medicine_verification_system/features/auth/data/local_auth_repository.dart';
import 'package:medicine_verification_system/features/auth/domain/auth_repository.dart';
import 'package:medicine_verification_system/features/auth/domain/user_role.dart';

class InMemorySessionStorage implements SessionStorage {
  int? _userId;

  @override
  Future<void> saveUserId(int userId) async {
    _userId = userId;
  }

  @override
  Future<int?> readUserId() async => _userId;

  @override
  Future<void> clear() async {
    _userId = null;
  }
}

void main() {
  late AppDatabase db;
  late InMemorySessionStorage session;
  late LocalAuthRepository repo;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    session = InMemorySessionStorage();
    repo = LocalAuthRepository(database: db, sessionStorage: session);
    await repo.initialize();
  });

  tearDown(() async {
    await db.close();
  });

  test('All four demo accounts login successfully with their own role', () async {
    for (final role in UserRole.values) {
      final user = await repo.login(
        email: role.demoEmail,
        password: role.demoPassword,
        expectedRole: role,
      );
      expect(user.email, role.demoEmail);
      expect(user.role, role);
    }
  });

  test('Demo seeding does not create duplicates on repeated initialize', () async {
    await repo.initialize();
    final allUsers = await db.select(db.users).get();
    expect(allUsers.length, 4);
  });

  test('Wrong password throws AuthException', () async {
    expect(
      () => repo.login(
        email: UserRole.vendor.demoEmail,
        password: 'WrongPassword1',
        expectedRole: UserRole.vendor,
      ),
      throwsA(isA<AuthException>()),
    );
  });

  test('Wrong role throws AuthException', () async {
    expect(
      () => repo.login(
        email: UserRole.vendor.demoEmail,
        password: UserRole.vendor.demoPassword,
        expectedRole: UserRole.customer,
      ),
      throwsA(
        predicate<AuthException>(
          (e) => e.message.contains('Vendor') && e.message.contains('Customer'),
        ),
      ),
    );
  });

  test('Registration hashes password, rejects duplicates, and allows login', () async {
    await repo.register(
      fullName: 'Asha Sharma',
      phone: '9876543210',
      email: 'asha@pharmacy.in',
      password: 'Password@123',
      role: UserRole.shopkeeper,
    );

    final row = await db.findUserByEmail('asha@pharmacy.in');
    expect(row, isNotNull);
    expect(row!.passwordHash, isNot('Password@123'));
    expect(row.passwordHash.startsWith(r'$2'), isTrue);

    expect(
      () => repo.register(
        fullName: 'Duplicate User',
        phone: '9876543219',
        email: 'asha@pharmacy.in',
        password: 'Password@123',
        role: UserRole.shopkeeper,
      ),
      throwsA(isA<AuthException>()),
    );

    final loggedIn = await repo.login(
      email: 'asha@pharmacy.in',
      password: 'Password@123',
      expectedRole: UserRole.shopkeeper,
    );
    expect(loggedIn.fullName, 'Asha Sharma');
    expect(loggedIn.role, UserRole.shopkeeper);
  });

  test('Session persists across repository restart until logout', () async {
    await repo.login(
      email: UserRole.supplier.demoEmail,
      password: UserRole.supplier.demoPassword,
      expectedRole: UserRole.supplier,
    );

    final restartedRepo = LocalAuthRepository(
      database: db,
      sessionStorage: session,
    );
    final restoredUser = await restartedRepo.getCurrentUser();
    expect(restoredUser, isNotNull);
    expect(restoredUser!.email, UserRole.supplier.demoEmail);

    await restartedRepo.logout();
    final afterLogout = await restartedRepo.getCurrentUser();
    expect(afterLogout, isNull);
  });
}
