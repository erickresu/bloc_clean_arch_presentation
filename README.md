# bloc_clean_arch_presentation

By **Erick Resurreccion**

A small Flutter app that teaches the **BLoC pattern** with a real login and
registration flow. Accounts are saved in a local **SQLite** database on the
device, so there is no server or API key to set up.

## Run it

```bash
flutter pub get
flutter run        # start an emulator or plug in a phone first
flutter test       # run all tests that need no device

# run the full register and login flow on a simulator or phone
flutter devices
flutter test integration_test -d <device-id>
```

Try it: tap **No account? Register**, create an account, then log in with the
same email and password. Close the app and open it again: the account is still
there, because it is saved in SQLite.

## Folder structure

Everything for one feature lives in one folder. Inside a feature, each screen
has its own `bloc/` (logic) and `view/` (widgets).

```
lib/
  main.dart                        app start: opens the database, provides the repository
  features/
    auth/                          the "auth" feature
      data/
        auth_database.dart         opens SQLite, creates the users table
        auth_repository.dart       register() and login(): the only code that touches the database
      login/
        bloc/
          login_event.dart         what the user did   (LoginSubmitted)
          login_state.dart         what the screen shows (LoginInitial, LoginLoading, LoginSuccess, LoginFailure)
          login_bloc.dart          turns events into states
        view/
          login_page.dart          the login screen
      register/
        bloc/
          register_event.dart      RegisterSubmitted
          register_state.dart      RegisterInitial, RegisterLoading, RegisterSuccess, RegisterFailure
          register_bloc.dart
        view/
          register_page.dart       the register screen
test/
  features/auth/...                same folders as lib/
  helpers/
    fake_auth_repository.dart      stand-in repository for widget tests
  readme_test.dart                 fails when this README and the files disagree
integration_test/
  auth_flow_test.dart              the whole flow on a real device
.claude/skills/                    instructions that teach the AI this project's patterns
CLAUDE.md                          project rules the AI reads at the start of every chat
```

The layers only talk in one direction:

```
view (widgets)  ──>  bloc (logic)  ──>  data (repository + SQLite)
```

A widget never talks to the database. A bloc never builds widgets.

## BLoC in one minute

BLoC stands for **Business Logic Component**. It has four parts:

| Part      | What it is                                  | Example in this app                |
|-----------|---------------------------------------------|------------------------------------|
| **Event** | Something that happened (input)             | `LoginSubmitted(email, password)`  |
| **Bloc**  | Receives events, does the work, emits states | `LoginBloc`                        |
| **State** | What the screen should show (output)        | `LoginLoading`, `LoginFailure(msg)` |
| **UI**    | Sends events and redraws itself from states | `LoginPage`                        |

The data always moves in a circle:

```
        ┌──────────── add(event) ────────────┐
        │                                    ▼
   ┌─────────┐                         ┌───────────┐      ┌────────────────┐
   │   UI    │                         │   Bloc    │ ───> │ AuthRepository │
   │ (page)  │                         │           │ <─── │   (SQLite)     │
   └─────────┘                         └───────────┘      └────────────────┘
        ▲                                    │
        └──────────── emit(state) ───────────┘
```

The UI never changes itself directly. It only **adds events** and
**reacts to states**.

## Walk-through: what happens when you tap "Login"

Follow along in the files.

**1. The UI adds an event.**
[login_page.dart](lib/features/auth/login/view/login_page.dart)

```dart
context.read<LoginBloc>().add(
  LoginSubmitted(email: _emailController.text, password: _passwordController.text),
);
```

`context.read<LoginBloc>()` finds the bloc that `BlocProvider` placed above
this page (see `main.dart`).

**2. The bloc handles the event.**
[login_bloc.dart](lib/features/auth/login/bloc/login_bloc.dart)

```dart
on<LoginSubmitted>(_onLoginSubmitted);   // "when this event comes, run this method"
```

Inside `_onLoginSubmitted`:

- Is an old error still the current state? `emit(LoginInitial())` first. A bloc
  skips a state that equals the current one, so without this step a second tap
  with the same mistake would show nothing.
- Empty fields? `emit(LoginFailure('Email and password are required'))` and stop.
  The database is not touched.
- Otherwise `emit(LoginLoading())`, then call `authRepository.login(...)`.
  - It works: `emit(LoginSuccess())`.
  - It throws `AuthException`: `emit(LoginFailure(e.message))`.

**3. The repository checks SQLite.**
[auth_repository.dart](lib/features/auth/data/auth_repository.dart)
finds the user by email, hashes the typed password with that user's salt, and
compares it with the stored hash. If they don't match, it throws
`AuthException('Invalid email or password')`.

**4. The UI reacts to each new state.**
`LoginPage` uses a `BlocConsumer`, which has two parts:

- `builder` **redraws** the screen for every state. For `LoginLoading` the
  button shows a spinner and is disabled.
- `listener` runs **one-time actions**: a green snackbar on `LoginSuccess`,
  a red snackbar on `LoginFailure`.

Rule of thumb: if it should happen once (snackbar, navigation, dialog), put it
in `listener`. If it is how the screen looks, put it in `builder`.

So a successful login produces these states, in order:

```
LoginInitial  ──tap──>  LoginLoading  ──>  LoginSuccess
```

## Walk-through: registering

Same circle, different bloc.

1. On the login page, **No account? Register** pushes `RegisterPage` and wraps
   it in its own `BlocProvider` that creates a `RegisterBloc`.
2. `RegisterPage` adds `RegisterSubmitted(email, password, confirmPassword)`.
3. `RegisterBloc` checks the fields are not empty and that the two passwords
   match. Then it emits `RegisterLoading` and calls `authRepository.register(...)`.
4. The repository inserts a row into the `users` table. If the email is
   already there, SQLite's `UNIQUE` rule fails and the repository throws
   `AuthException('Email is already registered')`.
5. On `RegisterSuccess` the page's `listener` shows a snackbar and
   `Navigator.pop`s back to the login page.

## How the pieces get connected (dependency injection)

[main.dart](lib/main.dart) builds everything once, at app start:

```dart
final database = await AuthDatabase.open();          // open SQLite
runApp(MainApp(authRepository: AuthRepository(database)));
```

- `RepositoryProvider` puts the single `AuthRepository` at the top of the app.
- Each `BlocProvider` creates its bloc with `context.read<AuthRepository>()`.
- `BlocProvider` also closes the bloc for you when its page is removed.

Because a bloc receives the repository from outside instead of creating it, a
test can pass in a fake repository. That is what the tests do.

## The database

[auth_database.dart](lib/features/auth/data/auth_database.dart) creates one
table the first time the app runs:

```sql
CREATE TABLE users (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  email         TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  salt          TEXT NOT NULL
)
```

Passwords are **never stored as plain text**. Each user gets a random salt,
and the table stores `sha256(salt + password)`. At login the typed password is
hashed the same way and the two hashes are compared.

This is fine for a demo. A production app would use a slow hash such as bcrypt
or argon2, or a real auth server.

## Tests

There are four kinds, from fastest to slowest:

| Kind | File | What it tests | How |
|------|------|---------------|-----|
| Bloc | `test/features/auth/login/login_bloc_test.dart` | `LoginBloc` emits the right states | Fake repository, no database |
| Bloc | `test/features/auth/register/register_bloc_test.dart` | `RegisterBloc` emits the right states | Fake repository, no database |
| Repository | `test/features/auth/data/auth_repository_test.dart` | register/login against real SQLite | In-memory SQLite (`sqflite_common_ffi`), empty for every test |
| Widget | `test/features/auth/login/login_page_test.dart` | Spinner, messages, navigation, small screens | The real app with a fake repository |
| Widget | `test/features/auth/register/register_page_test.dart` | Messages, going back to login, small screens | The real app with a fake repository |
| Device | `integration_test/auth_flow_test.dart` | Register, restart the app, log in | Real screens and real SQLite on a simulator or phone |

`test/readme_test.dart` is a small extra. It checks that this README mentions
every Dart file, so the docs cannot fall behind unnoticed.

A bloc test reads like the flow above: add an event, then expect the states in order.

```dart
bloc.add(const LoginSubmitted(email: 'a@b.com', password: 'good'));
expectLater(bloc.stream, emitsInOrder([const LoginLoading(), const LoginSuccess()]));
```

## Practice exercises

1. **Show/hide password.** Add an eye icon to the password field. Does this
   need a bloc, or is it only widget state? (Hint: it never leaves the screen.)
2. **Home page.** On `LoginSuccess`, navigate to a new `HomePage` instead of
   showing a snackbar. Which part of `BlocConsumer` should do it?
3. **Minimum password length.** Make `RegisterBloc` reject passwords shorter
   than 6 characters, and add a test for it first.
4. **Logout.** Add a `LogoutRequested` event. Where should it live, and which
   states does it need?
