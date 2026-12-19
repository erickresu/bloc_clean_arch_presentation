import 'package:bloc_clean_arch_presentation/features/auth/data/auth_repository.dart';
import 'package:bloc_clean_arch_presentation/features/auth/login/bloc/login_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fake repo: no network delay, predictable results.
class FakeAuthRepository implements AuthRepository {
  @override
  Future<void> login(String email, String password) async {
    if (password != 'good') {
      throw const AuthException('Invalid email or password');
    }
  }

  @override
  Future<void> register(String email, String password) async {}
}

void main() {
  late LoginBloc bloc;

  setUp(() => bloc = LoginBloc(FakeAuthRepository()));
  tearDown(() => bloc.close());

  test('initial state is LoginInitial', () {
    expect(bloc.state, const LoginInitial());
  });

  test('emits [Loading, Success] on valid login', () {
    bloc.add(const LoginSubmitted(email: 'a@b.com', password: 'good'));
    expectLater(
      bloc.stream,
      emitsInOrder([const LoginLoading(), const LoginSuccess()]),
    );
  });

  test('emits [Loading, Failure] on wrong password', () {
    bloc.add(const LoginSubmitted(email: 'a@b.com', password: 'bad'));
    expectLater(
      bloc.stream,
      emitsInOrder([
        const LoginLoading(),
        const LoginFailure('Invalid email or password'),
      ]),
    );
  });

  test('emits [Failure] on empty fields', () {
    bloc.add(const LoginSubmitted(email: '', password: ''));
    expectLater(
      bloc.stream,
      emits(const LoginFailure('Email and password are required')),
    );
  });
}
