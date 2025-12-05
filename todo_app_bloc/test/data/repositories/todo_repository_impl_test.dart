import 'package:test/test.dart';
import 'package:todo_app_bloc/data/repositories/todo_repository_impl.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';

void main() {
  group('TodoRepositoryImpl', () {
    late TodoRepositoryImpl repository;

    setUp(() {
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
      expect(todos.first.id, isNotEmpty); // ID should be generated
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

    test('should delete a todo', () async {
      final todo1 = Todo(id: '', title: 'Todo 1');
      final todo2 = Todo(id: '', title: 'Todo 2');
      await repository.addTodo(todo1);
      await repository.addTodo(todo2);

      final todosBeforeDelete = await repository.getTodos();
      await repository.deleteTodo(todosBeforeDelete.first.id);

      final todosAfterDelete = await repository.getTodos();
      expect(todosAfterDelete.length, 1);
      expect(todosAfterDelete.first.title, 'Todo 2');
    });

    test('should not delete if id does not exist', () async {
      final todo = Todo(id: '', title: 'Todo 1');
      await repository.addTodo(todo);

      await repository.deleteTodo('non_existent_id');

      final todos = await repository.getTodos();
      expect(todos.length, 1);
    });

    test('should not update if id does not exist', () async {
      final todo = Todo(id: '', title: 'Todo 1');
      await repository.addTodo(todo);

      final nonExistentTodo = Todo(
        id: 'non_existent_id',
        title: 'Updated',
        isCompleted: true,
      );
      await repository.updateTodo(nonExistentTodo);

      final todos = await repository.getTodos();
      expect(todos.length, 1);
      expect(todos.first.title, 'Todo 1');
      expect(todos.first.isCompleted, false);
    });
  });
}
