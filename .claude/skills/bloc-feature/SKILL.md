---
name: bloc-feature
description: Adds or changes a screen in this Flutter app using the BLoC pattern (events, states, bloc, page, wiring). Use whenever a task adds a screen, form or button that loads, saves or checks something, handles loading or error UI, or mentions bloc, cubit, event, state, BlocProvider or BlocConsumer, even if the user only says "add a profile page".
---

# BLoC feature

`lib/features/auth/login/` is the reference. Read it first and match its style.

## Does it need a bloc?

Use a bloc when the screen loads, saves or checks something. Use `setState` for
state that never leaves the widget, such as show/hide password.

## Files

```
lib/features/<feature>/
  data/<feature>_repository.dart
  <screen>/bloc/<screen>_event.dart
  <screen>/bloc/<screen>_state.dart
  <screen>/bloc/<screen>_bloc.dart
  <screen>/view/<screen>_page.dart
```

Give every screen its own folder, even when the feature has only one, so adding
a second screen moves nothing.

## Order of work

### 1. Events: what the user did

Name them in the past tense, after the action and not the result.

```dart
part of 'note_list_bloc.dart';

sealed class NoteListEvent extends Equatable {
  const NoteListEvent();

  @override
  List<Object?> get props => [];
}

final class NoteListRequested extends NoteListEvent {
  const NoteListRequested();
}
```

### 2. States: what the screen shows

One class per look of the screen. Put data only on the state that has it, so the
page cannot read notes while they are still loading.

```dart
part of 'note_list_bloc.dart';

sealed class NoteListState extends Equatable {
  const NoteListState();

  @override
  List<Object?> get props => [];
}

final class NoteListInitial extends NoteListState {
  const NoteListInitial();
}

final class NoteListLoading extends NoteListState {
  const NoteListLoading();
}

final class NoteListSuccess extends NoteListState {
  final List<String> notes;

  const NoteListSuccess(this.notes);

  @override
  List<Object?> get props => [notes];
}

final class NoteListFailure extends NoteListState {
  final String message;

  const NoteListFailure(this.message);

  @override
  List<Object?> get props => [message];
}
```

List every field in `props`. A missing field makes two different states look
equal, and the bloc then skips the second one.

### 3. Bloc: event in, states out

```dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/notes_repository.dart';

part 'note_list_event.dart';
part 'note_list_state.dart';

class NoteListBloc extends Bloc<NoteListEvent, NoteListState> {
  final NotesRepository notesRepository;

  NoteListBloc(this.notesRepository) : super(const NoteListInitial()) {
    on<NoteListRequested>(_onRequested);
  }

  Future<void> _onRequested(
    NoteListRequested event,
    Emitter<NoteListState> emit,
  ) async {
    emit(const NoteListLoading());
    try {
      emit(NoteListSuccess(await notesRepository.fetchNotes()));
    } on NotesException catch (e) {
      emit(NoteListFailure(e.message));
    }
  }
}
```

- Check input before emitting `Loading`, so bad input never reaches the repository.
- A bloc skips a state equal to the current one. If the handler can emit the
  same failure twice in a row, emit the `Initial` state first when the current
  state is a failure. Otherwise the second tap shows nothing. `LoginBloc` does this.
- The repository must turn every expected failure into its own exception with a
  message people can read. Any other error leaves the screen on `Loading`.

### 4. Page

- Send events with `context.read<XBloc>().add(...)`.
- `builder` is for how the screen looks. `listener` is for things that happen
  once: snackbar, navigation, dialog. Use `BlocBuilder` when nothing happens once.
- Disable the button while loading, so a double tap cannot submit twice.
- Put forms in a `SingleChildScrollView`. The keyboard covers half of a small phone.
- Dispose every `TextEditingController`.

### 5. Wiring

Provide the bloc where the page is opened, and create it from the repository:

```dart
BlocProvider(
  create: (context) =>
      NoteListBloc(context.read<NotesRepository>())
        ..add(const NoteListRequested()),
  child: const NoteListPage(),
)
```

Create a new repository once, in `main.dart`, and provide it above `MaterialApp`.
With two or more, use `MultiRepositoryProvider`.

## Finish

1. Write a bloc test and a widget test. The `flutter-tests` skill has the patterns.
2. Run `dart format lib test`, `flutter analyze` and `flutter test`.
3. Update the folder tree and test table in `README.md`.
