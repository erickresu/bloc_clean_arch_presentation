import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/auth_repository.dart';

part 'register_event.dart';
part 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final AuthRepository authRepository;

  RegisterBloc(this.authRepository) : super(const RegisterInitial()) {
    on<RegisterSubmitted>(_onRegisterSubmitted);
  }

  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    final email = event.email.trim();
    final password = event.password;

    // A bloc skips a state equal to the current one. Clear the old error first,
    // so the same error shows again on the next tap.
    if (state is RegisterFailure) emit(const RegisterInitial());

    if (email.isEmpty || password.isEmpty) {
      // Fields are empty: show error, skip the repository call
      emit(const RegisterFailure('Email and password are required'));
    } else if (password != event.confirmPassword) {
      // Passwords differ: show error, skip the repository call
      emit(const RegisterFailure('Passwords do not match'));
    } else {
      // Fields are valid: show loading, then save the user
      emit(const RegisterLoading());

      try {
        await authRepository.register(email, password);
        emit(const RegisterSuccess());
      } on AuthException catch (e) {
        emit(RegisterFailure(e.message));
      }
    }
  }
}
