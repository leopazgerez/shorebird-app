import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/presentation/bloc/todo_bloc.dart';
import 'package:todo_app_bloc/presentation/screens/todo_detail_screen.dart';
import 'package:todo_app_bloc/presentation/screens/trash_screen.dart';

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
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TrashScreen()),
              );
            },
            tooltip: 'Papelera',
          ),
        ],
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          if (state is TodoLoadInProgress) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TodoLoadSuccess) {
            final todos = state.todos;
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
          } else if (state is TodoLoadFailure) {
            return Center(child: Text(state.message));
          } else {
            return const Center(child: Text('Estado desconocido'));
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TodoDetailScreen()),
          );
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
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => TodoDetailScreen(todo: todo)),
        );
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
