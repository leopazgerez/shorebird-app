import '../../core/database/database_helper.dart';
import '../../core/errors/exceptions.dart' as app_exceptions;
import '../models/todo_model.dart';
import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import 'package:sqflite/sqflite.dart';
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
    final db = await _databaseHelper.database;
    await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Todo>> getTodos({int? limit, int? offset}) async {
    try {
      final db = await _databaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'todos',
        limit: limit,
        offset: offset,
        orderBy: 'id DESC',
      );
      return List.generate(maps.length, (i) {
        return TodoModel.fromJson(maps[i]);
      });
    } on DatabaseException {
      rethrow;
    } catch (e) {
      throw app_exceptions.RepositoryException(
        'Failed to fetch todos',
        code: 'FETCH_ERROR',
        originalError: e,
      );
    }
  }

  @override
  Future<int> getTodosCount({bool? showDeleted}) async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM todos${showDeleted != null ? ' WHERE isDeleted = ?' : ''}',
        showDeleted != null ? [showDeleted ? 1 : 0] : null,
      );
      return result.first['count'] as int? ?? 0;
    } on DatabaseException {
      rethrow;
    } catch (e) {
      throw app_exceptions.RepositoryException(
        'Failed to count todos',
        code: 'COUNT_ERROR',
        originalError: e,
      );
    }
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
