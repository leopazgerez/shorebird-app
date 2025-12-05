import 'package:test/test.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';

void main() {
  group('Todo', () {
    const tTodo = Todo(id: '1', title: 'Test Todo');

    test('should be a subclass of Equatable', () {
      expect(tTodo, isA<Todo>());
    });

    test('should have correct props', () {
      expect(tTodo.props, ['1', 'Test Todo', false]);
    });

    test(
      'should return a Todo with updated properties when copyWith is called',
      () {
        final updatedTodo = tTodo.copyWith(
          isCompleted: true,
          title: 'Updated Todo',
        );
        expect(
          updatedTodo,
          const Todo(id: '1', title: 'Updated Todo', isCompleted: true),
        );
      },
    );

    test(
      'should return a Todo with original properties when copyWith is called with null values',
      () {
        final updatedTodo = tTodo.copyWith();
        expect(updatedTodo, tTodo);
      },
    );
  });
}
