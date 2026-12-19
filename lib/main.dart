import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/auth/data/auth_database.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/login/bloc/login_bloc.dart';
import 'features/auth/login/view/login_page.dart';

Future<void> main() async {
  // Needed before using plugins (sqflite) ahead of runApp
  WidgetsFlutterBinding.ensureInitialized();

  final database = await AuthDatabase.open();
  runApp(MainApp(authRepository: AuthRepository(database)));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    // One AuthRepository shared by the login and register blocs
    return RepositoryProvider.value(
      value: authRepository,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: BlocProvider(
          create: (context) => LoginBloc(context.read<AuthRepository>()),
          child: const LoginPage(),
        ),
      ),
    );
  }
}
