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

    final todoMap = TodoModel.fromEntity(newTodo).toJson();

    todoMap['isCompleted'] = (todoMap['isCompleted'] == true) ? 1 : 0;

    await db.insert('todos', todoMap);
  }

  @override
  Future<void> deleteTodo(String id) async {
    final db = await _databaseHelper.database;
    await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Todo>> getTodos() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('todos');

    return List.generate(maps.length, (i) {
      final map = Map<String, dynamic>.from(maps[i]);
      map['isCompleted'] = (map['isCompleted'] == 1);
      return TodoModel.fromJson(map);
    });
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    final db = await _databaseHelper.database;
    final todoMap = TodoModel.fromEntity(todo).toJson();
    todoMap['isCompleted'] = (todoMap['isCompleted'] == true) ? 1 : 0;

    await db.update('todos', todoMap, where: 'id = ?', whereArgs: [todo.id]);
  }
}
