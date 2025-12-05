import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_bloc/core/navigation/navigation_service.dart';
import 'package:todo_app_bloc/core/utils/api_handler.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/presentation/bloc/todo_bloc.dart';

class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Tareas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              NavigationService.instance.goToTrash();
            },
            tooltip: 'Papelera',
          ),
        ],
      ),
      // Usamos BlocBuilder para obtener el estado y ApiHandler para construir la vista
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          return ApiHandler.buildLoadView(
            isLoading: state is TodoLoadInProgress,
            errorMessage: state is TodoLoadFailure ? state.message : null,
            onRetry: () => context.read<TodoBloc>().add(const LoadTodos()),
            onSuccess: () {
              // Aquí recuperamos los datos del estado exitoso
              final todos = (state is TodoLoadSuccess) ? state.todos : <Todo>[];
              
              if (todos.isEmpty) {
                return const Center(child: Text('Empieza añadiendo una tarea!'));
              }
              
              return ListView.builder(
                itemCount: todos.length,
                itemBuilder: (context, index) {
                  final todo = todos[index];
                  return _TodoItem(todo: todo);
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await NavigationService.instance.goToDetail();
          if (result == true && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Tarea guardada exitosamente')),
            );
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TodoItem extends StatelessWidget {
  final Todo todo;

  const _TodoItem({required this.todo});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Checkbox(
        value: todo.isCompleted,
        onChanged: (value) {
          context.read<TodoBloc>().add(
            UpdateTodo(todo.copyWith(isCompleted: value)),
          );
        },
      ),
      title: Text(
        todo.title,
        style: TextStyle(
          decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: todo.description.isNotEmpty
          ? Text(todo.description, maxLines: 1, overflow: TextOverflow.ellipsis)
          : null,
      onTap: () {
        NavigationService.instance.goToDetail(todo: todo);
      },
      trailing: IconButton(
        icon: const Icon(Icons.delete),
        onPressed: () {
          context.read<TodoBloc>().add(DeleteTodo(todo.id));
        },
      ),
    );
  }
}
