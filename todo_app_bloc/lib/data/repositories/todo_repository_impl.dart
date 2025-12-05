import 'package:todo_app_bloc/core/database/database_helper.dart';
import 'package:todo_app_bloc/data/models/todo_model.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/domain/repositories/todo_repository.dart';
import 'package:uuid/uuid.dart';

class TodoRepositoryImpl implements TodoRepository {
  final DatabaseHelper _databaseHelper;
  final Uuid _uuid;

  TodoRepositoryImpl({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper(),
      _uuid = const Uuid();

  @override
  Future<void> addTodo(Todo todo) async {
    final db = await _databaseHelper.database;
    final newTodo = todo.copyWith(id: _uuid.v4());
    await db.insert('todos', TodoModel.fromEntity(newTodo).toJson());
  }

  @override
  Future<void> deleteTodo(String id) async {
    // Soft delete
    final db = await _databaseHelper.database;
    await db.update(
      'todos',
      {'isDeleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteTodoForever(String id) async {
    // Hard delete
    final db = await _databaseHelper.database;
    await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Todo>> getTodos() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('todos');
    return List.generate(maps.length, (i) {
      return TodoModel.fromJson(maps[i]);
    });
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    final db = await _databaseHelper.database;
    await db.update(
      'todos',
      TodoModel.fromEntity(todo).toJson(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }
}
