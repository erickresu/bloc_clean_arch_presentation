import 'package:bloc_clean_arch_presentation/features/auth/data/auth_database.dart';
import 'package:bloc_clean_arch_presentation/features/auth/data/auth_repository.dart';
import 'package:bloc_clean_arch_presentation/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Runs on a simulator or phone, with the real screens and real SQLite.
/// Uses its own database file, so accounts in the app are not touched.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late String path;
  late Database db;

  /// Opens the file again and builds the app from scratch, like a restart.
  Future<void> startApp(WidgetTester tester) async {
    db = await openDatabase(
      path,
      version: 1,
      onCreate: AuthDatabase.createTables,
    );
    await tester.pumpWidget(
      MainApp(key: UniqueKey(), authRepository: AuthRepository(db)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> login(WidgetTester tester, String password) async {
    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'jane@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      password,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
  }

  setUp(() async {
    path = join(await getDatabasesPath(), 'auth_integration_test.db');
    await deleteDatabase(path);
  });
  tearDown(() async {
    await db.close();
    await deleteDatabase(path);
  });

  testWidgets('register, restart the app, then log in', (tester) async {
    await startApp(tester);

    await tester.tap(find.text('No account? Register'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'jane@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Confirm password'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pumpAndSettle();
    expect(find.text('Account created! Please log in.'), findsOneWidget);

    await db.close();
    await startApp(tester);

    await login(tester, 'wrong');
    expect(find.text('Invalid email or password'), findsOneWidget);
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
        .clearSnackBars();
    await tester.pumpAndSettle();

    await login(tester, 'secret123');
    expect(find.text('Successfully logged in!'), findsOneWidget);
  });
}
