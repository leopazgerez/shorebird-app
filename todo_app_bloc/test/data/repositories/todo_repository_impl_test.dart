import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:todo_app_bloc/core/database/database_helper.dart';
import 'package:todo_app_bloc/data/repositories/todo_repository_impl.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';

void main() {
  group('TodoRepositoryImpl (with DB)', () {
    late TodoRepositoryImpl repository;

    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      await DatabaseHelper().close();
      final dbPath = await getDatabasesPath();
      final path = '$dbPath/todo_app.db';
      await databaseFactory.deleteDatabase(path);
      repository = TodoRepositoryImpl();
    });

    test('should return an empty list initially', () async {
      final todos = await repository.getTodos();
      expect(todos, isEmpty);
    });

    test('should add a todo', () async {
      final todo = Todo(id: '', title: 'New Todo');
      await repository.addTodo(todo);
      final todos = await repository.getTodos();
      expect(todos.length, 1);
      expect(todos.first.title, 'New Todo');
      expect(todos.first.id, isNotEmpty);
    });

    test('should update a todo', () async {
      final todo = Todo(id: '', title: 'Original Todo');
      await repository.addTodo(todo);
      final addedTodo = (await repository.getTodos()).first;

      final updatedTodo = addedTodo.copyWith(
        isCompleted: true,
        title: 'Updated Todo',
      );
      await repository.updateTodo(updatedTodo);

      final todos = await repository.getTodos();
      expect(todos.length, 1);
      expect(todos.first, updatedTodo);
    });

    test('should soft delete a todo (mark as deleted)', () async {
      final todo1 = Todo(id: '', title: 'Todo 1');
      await repository.addTodo(todo1);

      final todosBeforeDelete = await repository.getTodos();
      await repository.deleteTodo(todosBeforeDelete.first.id);

      final todosAfterDelete = await repository.getTodos();
      // Length should be same because we fetch ALL todos in repo (BLoC filters)
      expect(todosAfterDelete.length, 1);
      expect(todosAfterDelete.first.isDeleted, true);
    });

    test('should permanently delete a todo', () async {
      final todo1 = Todo(id: '', title: 'Todo 1');
      await repository.addTodo(todo1);

      final todosBeforeDelete = await repository.getTodos();
      await repository.deleteTodoForever(todosBeforeDelete.first.id);

      final todosAfterDelete = await repository.getTodos();
      expect(todosAfterDelete.length, 0);
    });
  });
}
