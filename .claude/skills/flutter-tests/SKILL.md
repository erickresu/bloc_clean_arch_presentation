---
name: flutter-tests
description: Picks and writes the right kind of test for this Flutter app - repository, bloc, widget or device test - using its fakes and patterns. Use when asked to add, fix or explain tests, when a feature or bug fix is finished and needs proof, or when someone asks "does it really work".
---

# Flutter tests

## Pick the kind

| Kind | Proves | Put it in |
|------|--------|-----------|
| Repository | Data is saved, read and rejected correctly | `test/features/<feature>/data/` |
| Bloc | An event gives the right states in the right order | `test/features/<feature>/<screen>/<screen>_bloc_test.dart` |
| Widget | People see the right thing, and buttons work | `test/features/<feature>/<screen>/<screen>_page_test.dart` |
| Device | The real app works from start to end | `integration_test/` |

Test a rule in the lowest layer that has it, because lower tests are faster and
point closer to the bug. Keep device tests to one per main flow.

For a bug, write the test first and watch it fail. A test that never failed may
not be testing the bug at all.

## Repository

Use real SQLite in memory, not a fake database, so constraints like `UNIQUE` run
for real. Copy the setup in `auth_repository_test.dart`. Cover the normal case,
each error message, and a closed database (`await db.close()` first).

## Bloc

Pass in a fake repository, add an event, then expect the states:

```dart
bloc.add(const LoginSubmitted(email: 'a@b.com', password: 'bad'));
await expectLater(
  bloc.stream,
  emitsInOrder([
    const LoginLoading(),
    const LoginFailure('Invalid email or password'),
  ]),
);
```

`bloc.stream` does not replay the first state. Check it with `bloc.state`.

## Widget

Start the whole `MainApp` with `FakeAuthRepository` from `test/helpers/`, so
navigation and wiring are tested too:

```dart
final repository = FakeAuthRepository()..error = 'Invalid email or password';
await tester.pumpWidget(MainApp(authRepository: repository));
await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
await tester.pumpAndSettle();
```

- To see the loading UI, set `repository.pending = Completer<void>()`, tap, then
  call `pump()`. `pumpAndSettle()` times out while a spinner is turning.
- Test the same error twice in a row, with the snackbar gone in between.
- Test forms on a small phone with the keyboard open. An overflow fails the test:

```dart
tester.view.devicePixelRatio = 1;
tester.view.physicalSize = const Size(360, 640);
tester.view.viewInsets = const FakeViewPadding(bottom: 270);
addTearDown(tester.view.reset);
```

- Find things by the text people see, not by key or position.

## Device

`integration_test/auth_flow_test.dart` runs the real screens with real SQLite.
Give each test its own database file and delete it after, so it never touches
accounts saved in the app.

```bash
flutter devices
flutter test integration_test -d <device-id>
```

## Finish

Run `flutter analyze` and `flutter test`, and add new test files to the table in
`README.md`. Report what ran and what did not. If no device test ran, say so.
