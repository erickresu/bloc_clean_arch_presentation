import 'dart:async';

import 'package:bloc_clean_arch_presentation/features/auth/data/auth_repository.dart';

/// Fake repo for widget tests. Records calls, and can fail or stay pending.
class FakeAuthRepository implements AuthRepository {
  /// When set, every call throws an [AuthException] with this message.
  String? error;

  /// When set, every call waits for it, so a test can look at the loading UI.
  Completer<void>? pending;

  final calls = <String>[];

  Future<void> _respond(String call) async {
    calls.add(call);
    await pending?.future;
    final message = error;
    if (message != null) throw AuthException(message);
  }

  @override
  Future<void> login(String email, String password) =>
      _respond('login $email $password');

  @override
  Future<void> register(String email, String password) =>
      _respond('register $email $password');
}
