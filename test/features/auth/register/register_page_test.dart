import 'package:bloc_clean_arch_presentation/features/auth/login/view/login_page.dart';
import 'package:bloc_clean_arch_presentation/features/auth/register/view/register_page.dart';
import 'package:bloc_clean_arch_presentation/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository());

  Future<void> openRegister(WidgetTester tester) async {
    await tester.pumpWidget(MainApp(authRepository: repository));
    await tester.tap(find.text('No account? Register'));
    await tester.pumpAndSettle();
  }

  Future<void> submit(
    WidgetTester tester, {
    required String confirmPassword,
  }) async {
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
      confirmPassword,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pumpAndSettle();
  }

  testWidgets('goes back to login after registering', (tester) async {
    await openRegister(tester);
    await submit(tester, confirmPassword: 'secret123');

    expect(find.byType(RegisterPage), findsNothing);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Account created! Please log in.'), findsOneWidget);
    expect(repository.calls, ['register jane@example.com secret123']);
  });

  testWidgets('shows the mismatch error every time Register is tapped', (
    tester,
  ) async {
    await openRegister(tester);

    for (var attempt = 1; attempt <= 2; attempt++) {
      await submit(tester, confirmPassword: 'different');
      expect(
        find.text('Passwords do not match'),
        findsOneWidget,
        reason: 'attempt $attempt',
      );
      // Let the snackbar time out before the next attempt.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }
    expect(repository.calls, isEmpty);
  });

  testWidgets('stays open and shows the error when registering fails', (
    tester,
  ) async {
    repository.error = 'Email is already registered';
    await openRegister(tester);
    await submit(tester, confirmPassword: 'secret123');

    expect(find.byType(RegisterPage), findsOneWidget);
    expect(find.text('Email is already registered'), findsOneWidget);
  });

  testWidgets('fits a small phone with the keyboard open', (tester) async {
    await openRegister(tester);

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.view.viewInsets = const FakeViewPadding(bottom: 270);
    addTearDown(tester.view.reset);

    // An overflow throws during layout, which fails the test.
    await tester.pump();
  });
}
