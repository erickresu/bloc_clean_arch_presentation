# Project rules

A Flutter teaching app: BLoC login and register with local SQLite. Interns read
this code, so prefer clear over clever.

## Commands

```bash
dart format lib test integration_test
flutter analyze
flutter test
flutter test integration_test -d <device-id>   # needs a simulator or phone
```

## Keep README.md up to date

When you add, rename, move or delete a Dart file, or change how a flow works,
update `README.md` in the same change without being asked: the folder tree, the
test table, and any walk-through or code sample that no longer matches the code.

`test/readme_test.dart` fails when the README and the files disagree. It only
checks file names, so check the explanations yourself.
