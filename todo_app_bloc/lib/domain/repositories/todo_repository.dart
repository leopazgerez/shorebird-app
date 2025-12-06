import '../entities/todo.dart';

abstract class TodoRepository {
  Future<List<Todo>> getTodos({int? limit, int? offset});
  Future<int> getTodosCount({bool? showDeleted});
  Future<void> addTodo(Todo todo);
  Future<void> updateTodo(Todo todo);
  Future<void> deleteTodo(String id);
  Future<void> deleteTodoForever(String id);
}
