import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_bloc/core/navigation/navigation_service.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/presentation/bloc/todo_bloc.dart';

class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Trigger load of deleted items when entering this screen
    context.read<TodoBloc>().add(const LoadTodos(showDeleted: true));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Papelera'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Load normal todos when going back
            context.read<TodoBloc>().add(const LoadTodos(showDeleted: false));
            NavigationService.instance.goBack();
          },
        ),
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          if (state is TodoLoadInProgress) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TodoLoadSuccess) {
            final todos = state.todos;
            if (todos.isEmpty) {
              return const Center(child: Text('La papelera está vacía'));
            }
            return ListView.builder(
              itemCount: todos.length,
              itemBuilder: (context, index) {
                final todo = todos[index];
                return _TrashItem(todo: todo);
              },
            );
          } else if (state is TodoLoadFailure) {
            return Center(child: Text(state.message));
          } else {
            return const Center(child: Text('Algo salió mal'));
          }
        },
      ),
    );
  }
}

class _TrashItem extends StatelessWidget {
  final Todo todo;

  const _TrashItem({required this.todo});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        todo.title,
        style: const TextStyle(decoration: TextDecoration.lineThrough),
      ),
      subtitle: Text(
        todo.description,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.restore),
            onPressed: () {
              context.read<TodoBloc>().add(RestoreTodo(todo));
            },
            tooltip: 'Restaurar',
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.red),
            onPressed: () {
              context.read<TodoBloc>().add(DeleteTodoForever(todo.id));
            },
            tooltip: 'Borrar para siempre',
          ),
        ],
      ),
    );
  }
}