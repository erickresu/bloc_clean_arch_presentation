import 'package:bloc_clean_arch_presentation/features/auth/data/auth_repository.dart';
import 'package:bloc_clean_arch_presentation/features/auth/register/bloc/register_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fake repo: no network delay, predictable results.
class FakeAuthRepository implements AuthRepository {
  @override
  Future<void> login(String email, String password) async {}

  @override
  Future<void> register(String email, String password) async {
    if (email == 'taken@example.com') {
      throw const AuthException('Email is already registered');
    }
  }
}

void main() {
  late RegisterBloc bloc;

  setUp(() => bloc = RegisterBloc(FakeAuthRepository()));
  tearDown(() => bloc.close());

  test('initial state is RegisterInitial', () {
    expect(bloc.state, const RegisterInitial());
  });

  test('emits [Loading, Success] on valid register', () {
    bloc.add(
      const RegisterSubmitted(
        email: 'jane@example.com',
        password: 'secret123',
        confirmPassword: 'secret123',
      ),
    );
    expectLater(
      bloc.stream,
      emitsInOrder([const RegisterLoading(), const RegisterSuccess()]),
    );
  });

  test('emits [Loading, Failure] when API rejects email', () {
    bloc.add(
      const RegisterSubmitted(
        email: 'taken@example.com',
        password: 'secret123',
        confirmPassword: 'secret123',
      ),
    );
    expectLater(
      bloc.stream,
      emitsInOrder([
        const RegisterLoading(),
        const RegisterFailure('Email is already registered'),
      ]),
    );
  });

  test('emits [Failure] on empty fields', () {
    bloc.add(
      const RegisterSubmitted(email: '', password: '', confirmPassword: ''),
    );
    expectLater(
      bloc.stream,
      emits(const RegisterFailure('Email and password are required')),
    );
  });

  test('emits [Failure] when passwords do not match', () {
    bloc.add(
      const RegisterSubmitted(
        email: 'jane@example.com',
        password: 'secret123',
        confirmPassword: 'other',
      ),
    );
    expectLater(
      bloc.stream,
      emits(const RegisterFailure('Passwords do not match')),
    );
  });
}
