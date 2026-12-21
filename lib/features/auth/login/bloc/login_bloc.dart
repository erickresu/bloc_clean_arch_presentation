import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/auth_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository authRepository;

  LoginBloc(this.authRepository) : super(const LoginInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    final email = event.email.trim();
    final password = event.password;

    // A bloc skips a state equal to the current one. Clear the old error first,
    // so the same error shows again on the next tap.
    if (state is LoginFailure) emit(const LoginInitial());

    if (email.isEmpty || password.isEmpty) {
      // Fields are empty: show error, skip the repository call
      emit(const LoginFailure('Email and password are required'));
    } else {
      // Fields are filled: show loading, then check the database
      emit(const LoginLoading());

      try {
        await authRepository.login(email, password);
        emit(const LoginSuccess());
      } on AuthException catch (e) {
        emit(LoginFailure(e.message));
      }
    }
  }
}
