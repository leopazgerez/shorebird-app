import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/navigation/navigation_service.dart';
import 'data/repositories/code_push_repository_impl.dart';
import 'data/repositories/todo_repository_impl.dart';
import 'domain/repositories/code_push_repository.dart';
import 'domain/repositories/todo_repository.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/code_push/code_push_bloc.dart';
import 'presentation/bloc/code_push/code_push_event.dart';
import 'presentation/bloc/code_push/code_push_state.dart';
import 'presentation/bloc/todo/todo_bloc.dart';

void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  late final AuthBloc _authBloc;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc();
    NavigationService.instance.init(authBloc: _authBloc);
  }

  @override
  void dispose() {
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TodoRepository>(
          create: (context) => TodoRepositoryImpl(),
        ),
        RepositoryProvider<CodePushRepository>(
          create: (context) => CodePushRepositoryImpl(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authBloc),
          BlocProvider(
            create: (context) => TodoBloc(
              todoRepository: context.read<TodoRepository>(),
            )..add(const LoadTodos()),
          ),
          BlocProvider(
            create: (context) => CodePushBloc(
              repository: context.read<CodePushRepository>(),
            )..add(CheckForUpdate()),
          ),
        ],
        child: MaterialApp.router(
          title: 'Bloc To-Do App',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          routerConfig: NavigationService.instance.router,
          builder: (context, child) {
            return BlocListener<CodePushBloc, CodePushState>(
              listener: (context, state) {
                if (state is CodePushUpdateAvailable) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Nueva actualización disponible'),
                      action: SnackBarAction(
                        label: 'Descargar',
                        onPressed: () {
                          context.read<CodePushBloc>().add(DownloadUpdate());
                        },
                      ),
                    ),
                  );
                } else if (state is CodePushReadyToRestart) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Actualización lista. Reinicia la app.'),
                      duration: Duration(seconds: 5),
                    ),
                  );
                } else if (state is CodePushFailure) {
                  // Opcional: mostrar error solo en debug o log
                  debugPrint('CodePush Error: ${state.message}');
                }
              },
              child: child!,
            );
          },
        ),
      ),
    );
  }
}
