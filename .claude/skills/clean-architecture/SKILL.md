---
name: clean-architecture
description: Decides which layer code belongs in for this Flutter app (view, bloc, domain, data) and checks that imports point the right way. Use when adding a repository, database, API, model, entity or use case, when asked where code should go, when refactoring or splitting files, or when reviewing structure, layers, dependencies or "clean arch".
---

# Clean architecture

Each layer knows only the one below it:

```
view  ──>  bloc  ──>  data
```

This lets you swap SQLite for an API without touching a screen, and test a bloc
without a database.

## What goes where

| Layer | Holds | Never holds |
|-------|-------|-------------|
| `view/` | Widgets, controllers, navigation, snackbars | SQL, HTTP, business rules |
| `bloc/` | Input checks, order of states, calls to a repository | Widgets, `BuildContext`, SQL |
| `data/` | SQL, HTTP, hashing, mapping rows to models, exceptions | Widgets, blocs |

`main.dart` sits outside the layers. It creates the real objects and connects them.

One exception: a page may import a repository type to pass it to the bloc of a
page it opens, as `login_page.dart` does. It must not call the repository.

## When to add a domain layer

`auth` has none on purpose. A use case that only forwards one call is an extra
file to read with nothing in it. Add `domain/` to a feature when one of these is true:

- The same data comes from two places, such as an API and SQLite.
- Two blocs need the same business rule.
- The database or API shape is awkward for the rest of the app.

Then the arrows change, and `data` depends on `domain`:

```
view  ──>  bloc  ──>  domain  <──  data
```

```
lib/features/<feature>/
  domain/
    note.dart                      entity: a plain Dart class
    notes_repository.dart          the contract
    search_notes.dart              use case, only when it holds a real rule
  data/
    sqlite_notes_repository.dart   does the work
```

```dart
// domain/notes_repository.dart
abstract interface class NotesRepository {
  Future<List<Note>> fetchNotes();
}

// data/sqlite_notes_repository.dart
class SqliteNotesRepository implements NotesRepository { ... }
```

Move the feature's exception into `domain/` too, because the bloc catches it.
`domain/` imports only Dart and small pure packages such as `equatable`.

Add the layer to the feature that needs it. Leave the other features alone.

## Check it

Each command should print nothing:

```bash
# Database and network packages stay in data/
grep -rnE "package:(sqflite|http|dio)" lib | grep -v "/data/"

# Blocs and repositories do not import Flutter widgets
grep -rnE "package:flutter/" lib/features --include="*_bloc.dart" --include="*_repository.dart"

# Data does not know about blocs or pages
grep -rnE "import .*(_bloc|_page)\.dart" lib/features/*/data

# Domain does not know about data
grep -rnE "import .*/data/" lib/features/*/domain 2>/dev/null
```

When reviewing, report each problem as file, line, the rule it breaks, and where
the code should move. Then ask before moving files, because moves are hard to
review when mixed with other changes.
