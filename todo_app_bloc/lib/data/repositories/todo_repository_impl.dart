import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/domain/repositories/todo_repository.dart';
import 'package:uuid/uuid.dart';

class TodoRepositoryImpl implements TodoRepository {
  final List<Todo> _todos = [];
  final Uuid _uuid = const Uuid();

  @override
  Future<void> addTodo(Todo todo) async {
    _todos.add(todo.copyWith(id: _uuid.v4()));
  }

  @override
  Future<void> deleteTodo(String id) async {
    _todos.removeWhere((todo) => todo.id == id);
  }

  @override
  Future<List<Todo>> getTodos() async {
    return Future.value(List.from(_todos));
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    final index = _todos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      _todos[index] = todo;
    }
  }
}
