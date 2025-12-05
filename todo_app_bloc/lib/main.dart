import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_bloc/core/navigation/navigation_service.dart';
import 'package:todo_app_bloc/data/repositories/todo_repository_impl.dart';
import 'package:todo_app_bloc/domain/repositories/todo_repository.dart';
import 'package:todo_app_bloc/presentation/bloc/auth/auth_bloc.dart';
import 'package:todo_app_bloc/presentation/bloc/todo/todo_bloc.dart';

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
    return RepositoryProvider<TodoRepository>(
      create: (context) => TodoRepositoryImpl(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authBloc),
          BlocProvider(
            create: (context) =>
                TodoBloc(todoRepository: context.read<TodoRepository>())
                  ..add(const LoadTodos()), // Removed 'const' if LoadTodos is not const constructor, but it usually is. Checked usages, seems ok.
          ),
        ],
        child: MaterialApp.router(
          title: 'Bloc To-Do App',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          routerConfig: NavigationService.instance.router,
        ),
      ),
    );
  }
}