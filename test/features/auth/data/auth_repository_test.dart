import 'package:bloc_clean_arch_presentation/features/auth/data/auth_database.dart';
import 'package:bloc_clean_arch_presentation/features/auth/data/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Matcher throwsAuthMessage(String message) =>
    throwsA(isA<AuthException>().having((e) => e.message, 'message', message));

void main() {
  late Database db;
  late AuthRepository repository;

  // Real SQLite, but in memory: every test starts with an empty database.
  setUpAll(sqfliteFfiInit);
  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: AuthDatabase.createTables,
      ),
    );
    repository = AuthRepository(db);
  });
  tearDown(() => db.close());

  test('register then login with same email and password works', () async {
    await repository.register('jane@example.com', 'secret123');

    await expectLater(
      repository.login('jane@example.com', 'secret123'),
      completes,
    );
  });

  test('email match ignores upper/lower case', () async {
    await repository.register('Jane@Example.com', 'secret123');

    await expectLater(
      repository.login('jane@example.com', 'secret123'),
      completes,
    );
  });

  test('password is stored hashed, not as plain text', () async {
    await repository.register('jane@example.com', 'secret123');

    final row = (await db.query('users')).single;
    expect(row['password_hash'], isNot('secret123'));
    expect(row['password_hash'].toString().contains('secret123'), isFalse);
  });

  test('login with wrong password fails', () async {
    await repository.register('jane@example.com', 'secret123');

    await expectLater(
      repository.login('jane@example.com', 'wrong'),
      throwsAuthMessage('Invalid email or password'),
    );
  });

  test('login with unknown email fails with same message', () async {
    await expectLater(
      repository.login('nobody@example.com', 'secret123'),
      throwsAuthMessage('Invalid email or password'),
    );
  });

  test('register same email twice fails', () async {
    await repository.register('jane@example.com', 'secret123');

    await expectLater(
      repository.register('jane@example.com', 'other456'),
      throwsAuthMessage('Email is already registered'),
    );
  });

  test('database failures become AuthException, not a crash', () async {
    await db.close();

    await expectLater(
      repository.login('jane@example.com', 'secret123'),
      throwsAuthMessage('Could not log in'),
    );
    await expectLater(
      repository.register('jane@example.com', 'secret123'),
      throwsAuthMessage('Could not create account'),
    );
  });
}
