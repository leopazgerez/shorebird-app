import 'package:todo_app_bloc/domain/entities/todo.dart';

abstract class TodoRepository {
  Future<List<Todo>> getTodos();
  Future<void> addTodo(Todo todo);
  Future<void> updateTodo(Todo todo);
  Future<void> deleteTodo(String id); // This will be soft delete now
  Future<void> deleteTodoForever(String id); // This is hard delete
}
