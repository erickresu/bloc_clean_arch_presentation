import 'dart:async';

import 'package:bloc_clean_arch_presentation/features/auth/register/view/register_page.dart';
import 'package:bloc_clean_arch_presentation/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;

  final emailField = find.widgetWithText(TextField, 'Email');
  final passwordField = find.widgetWithText(TextField, 'Password');
  final loginButton = find.widgetWithText(ElevatedButton, 'Login');

  setUp(() => repository = FakeAuthRepository());

  Future<void> submit(WidgetTester tester) async {
    await tester.enterText(emailField, 'jane@example.com');
    await tester.enterText(passwordField, 'secret123');
    await tester.tap(loginButton);
    await tester.pump();
  }

  testWidgets('shows a spinner while loading, then the success message', (
    tester,
  ) async {
    repository.pending = Completer<void>();
    await tester.pumpWidget(MainApp(authRepository: repository));

    await submit(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);

    repository.pending!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Successfully logged in!'), findsOneWidget);
    expect(repository.calls, ['login jane@example.com secret123']);
  });

  testWidgets('shows the error from the repository', (tester) async {
    repository.error = 'Invalid email or password';
    await tester.pumpWidget(MainApp(authRepository: repository));

    await submit(tester);
    await tester.pumpAndSettle();

    expect(find.text('Invalid email or password'), findsOneWidget);
  });

  testWidgets('shows the empty-field error every time Login is tapped', (
    tester,
  ) async {
    await tester.pumpWidget(MainApp(authRepository: repository));

    for (var attempt = 1; attempt <= 2; attempt++) {
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      expect(
        find.text('Email and password are required'),
        findsOneWidget,
        reason: 'attempt $attempt',
      );
      // Let the snackbar time out before the next attempt.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }
    expect(repository.calls, isEmpty);
  });

  testWidgets('hides the password', (tester) async {
    await tester.pumpWidget(MainApp(authRepository: repository));

    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);
  });

  testWidgets('opens the register page', (tester) async {
    await tester.pumpWidget(MainApp(authRepository: repository));

    await tester.tap(find.text('No account? Register'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterPage), findsOneWidget);
  });

  testWidgets('fits a small phone with the keyboard open', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.view.viewInsets = const FakeViewPadding(bottom: 270);
    addTearDown(tester.view.reset);

    // An overflow throws during layout, which fails the test.
    await tester.pumpWidget(MainApp(authRepository: repository));
  });
}
