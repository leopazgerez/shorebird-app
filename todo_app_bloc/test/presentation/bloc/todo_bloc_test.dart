import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/domain/repositories/todo_repository.dart';
import 'package:todo_app_bloc/presentation/bloc/todo/todo_bloc.dart';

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
          () => mockTodoRepository.getTodos(limit: any(named: 'limit'), offset: any(named: 'offset')),
        ).thenAnswer((_) async => const [Todo(id: '1', title: 'Test Todo')]);
        return todoBloc;
      },
      act: (bloc) => bloc.add(const LoadTodos()),
      expect: () => <TodoState>[
        TodoLoadInProgress(),
        const TodoLoadSuccess(
          todos: [Todo(id: '1', title: 'Test Todo')],
          hasReachedMax: true,
          currentPage: 0,
        ),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'emits [TodoLoadSuccess] with new todo when AddTodo is added',
      build: () {
        when(
          () => mockTodoRepository.addTodo(any()),
        ).thenAnswer((_) async => Future.value());
        when(
          () => mockTodoRepository.getTodos(limit: any(named: 'limit'), offset: any(named: 'offset')),
        ).thenAnswer((_) async => const [Todo(id: '1', title: 'New Todo')]);
        return todoBloc;
      },
      seed: () => const TodoLoadSuccess(todos: []),
      act: (bloc) => bloc.add(const AddTodo('New Todo', 'Desc')),
      wait: const Duration(milliseconds: 600),
      expect: () => <TodoState>[
        const TodoLoadSuccess(
          todos: [Todo(id: '1', title: 'New Todo')],
          hasReachedMax: true,
          currentPage: 0,
        ),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'emits [TodoLoadSuccess] with filtered deleted todos',
      build: () {
        when(() => mockTodoRepository.getTodos(limit: any(named: 'limit'), offset: any(named: 'offset'))).thenAnswer(
          (_) async => const [
            Todo(id: '1', title: 'Active'),
            Todo(id: '2', title: 'Deleted', isDeleted: true),
          ],
        );
        return todoBloc;
      },
      act: (bloc) => bloc.add(const LoadTodos(showDeleted: false)),
      expect: () => <TodoState>[
        TodoLoadInProgress(),
        const TodoLoadSuccess(
          todos: [Todo(id: '1', title: 'Active')],
          hasReachedMax: true,
          currentPage: 0,
        ),
      ],
    );
  });
}
