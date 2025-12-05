import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/domain/repositories/todo_repository.dart';
import 'package:todo_app_bloc/presentation/bloc/todo_bloc.dart';

// Mock class for TodoRepository
class MockTodoRepository extends Mock implements TodoRepository {}

void main() {
  group('TodoBloc', () {
    late MockTodoRepository mockTodoRepository;
    late TodoBloc todoBloc;

    setUpAll(() {
      registerFallbackValue(
        const Todo(id: 'fallbackId', title: 'Fallback Title'),
      );
    });

    setUp(() {
      mockTodoRepository = MockTodoRepository();
      todoBloc = TodoBloc(todoRepository: mockTodoRepository);
    });

    tearDown(() {
      todoBloc.close();
    });

    test('initial state is TodoInitial', () {
      expect(todoBloc.state, TodoInitial());
    });

    blocTest<TodoBloc, TodoState>(
      'emits [TodoLoadInProgress, TodoLoadSuccess] when LoadTodos is added',
      build: () {
        when(
          () => mockTodoRepository.getTodos(),
        ).thenAnswer((_) async => const [Todo(id: '1', title: 'Test Todo')]);
        return todoBloc;
      },
      act: (bloc) => bloc.add(LoadTodos()),
      expect: () => <TodoState>[
        TodoLoadInProgress(),
        const TodoLoadSuccess([Todo(id: '1', title: 'Test Todo')]),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'emits [TodoLoadInProgress, TodoLoadFailure] when LoadTodos fails',
      build: () {
        when(
          () => mockTodoRepository.getTodos(),
        ).thenThrow(Exception('Failed to load todos'));
        return todoBloc;
      },
      act: (bloc) => bloc.add(LoadTodos()),
      expect: () => <TodoState>[
        TodoLoadInProgress(),
        const TodoLoadFailure('Exception: Failed to load todos'),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'emits [TodoLoadSuccess] with new todo when AddTodo is added',
      build: () {
        when(
          () => mockTodoRepository.addTodo(any()),
        ).thenAnswer((_) async => Future.value());
        when(
          () => mockTodoRepository.getTodos(),
        ).thenAnswer((_) async => const [Todo(id: '1', title: 'New Todo')]);
        return todoBloc;
      },
      seed: () => const TodoLoadSuccess([]),
      act: (bloc) => bloc.add(const AddTodo('New Todo')),
      expect: () => <TodoState>[
        const TodoLoadSuccess([Todo(id: '1', title: 'New Todo')]),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'emits [TodoLoadSuccess] with updated todo when UpdateTodo is added',
      build: () {
        when(
          () => mockTodoRepository.updateTodo(any()),
        ).thenAnswer((_) async => Future.value());
        when(() => mockTodoRepository.getTodos()).thenAnswer(
          (_) async => const [
            Todo(id: '1', title: 'Updated Todo', isCompleted: true),
          ],
        );
        return todoBloc;
      },
      seed: () =>
          const TodoLoadSuccess([Todo(id: '1', title: 'Original Todo')]),
      act: (bloc) => bloc.add(
        const UpdateTodo(
          Todo(id: '1', title: 'Updated Todo', isCompleted: true),
        ),
      ),
      expect: () => <TodoState>[
        const TodoLoadSuccess([
          Todo(id: '1', title: 'Updated Todo', isCompleted: true),
        ]),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'emits [TodoLoadSuccess] with todo removed when DeleteTodo is added',
      build: () {
        when(
          () => mockTodoRepository.deleteTodo(any()),
        ).thenAnswer((_) async => Future.value());
        when(
          () => mockTodoRepository.getTodos(),
        ).thenAnswer((_) async => const []);
        return todoBloc;
      },
      seed: () =>
          const TodoLoadSuccess([Todo(id: '1', title: 'Todo to delete')]),
      act: (bloc) => bloc.add(const DeleteTodo('1')),
      expect: () => <TodoState>[const TodoLoadSuccess([])],
    );
  });
}
