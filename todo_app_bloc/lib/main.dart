import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_bloc/data/repositories/todo_repository_impl.dart';
import 'package:todo_app_bloc/domain/repositories/todo_repository.dart';
import 'package:todo_app_bloc/presentation/bloc/todo_bloc.dart';
import 'package:todo_app_bloc/presentation/screens/todo_screen.dart';

void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<TodoRepository>(
      create: (context) => TodoRepositoryImpl(),
      child: BlocProvider(
        create: (context) =>
            TodoBloc(todoRepository: context.read<TodoRepository>())
              ..add(LoadTodos()),
        child: MaterialApp(
          title: 'Bloc To-Do App',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          home: const TodoScreen(),
        ),
      ),
    );
  }
}
