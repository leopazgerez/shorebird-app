import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/presentation/bloc/todo_bloc.dart';
import 'package:todo_app_bloc/presentation/screens/todo_screen.dart';

class MockTodoBloc extends MockBloc<TodoEvent, TodoState> implements TodoBloc {}

void main() {
  group('TodoScreen', () {
    late MockTodoBloc mockTodoBloc;

    setUp(() {
      mockTodoBloc = MockTodoBloc();
    });

    testWidgets(
      'renders CircularProgressIndicator when state is TodoLoadInProgress',
      (tester) async {
        when(() => mockTodoBloc.state).thenReturn(TodoLoadInProgress());

        await tester.pumpWidget(
          BlocProvider<TodoBloc>.value(
            value: mockTodoBloc,
            child: const MaterialApp(home: TodoScreen()),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets('renders list of todos when state is TodoLoadSuccess', (
      tester,
    ) async {
      const todos = [
        Todo(id: '1', title: 'Todo 1'),
        Todo(id: '2', title: 'Todo 2', isCompleted: true),
      ];
      when(() => mockTodoBloc.state).thenReturn(const TodoLoadSuccess(todos));

      await tester.pumpWidget(
        BlocProvider<TodoBloc>.value(
          value: mockTodoBloc,
          child: const MaterialApp(home: TodoScreen()),
        ),
      );

      expect(find.text('Todo 1'), findsOneWidget);
      expect(find.text('Todo 2'), findsOneWidget);
      expect(find.byType(Checkbox), findsNWidgets(2));
    });

    testWidgets('renders error message when state is TodoLoadFailure', (
      tester,
    ) async {
      when(
        () => mockTodoBloc.state,
      ).thenReturn(const TodoLoadFailure('Error loading todos'));

      await tester.pumpWidget(
        BlocProvider<TodoBloc>.value(
          value: mockTodoBloc,
          child: const MaterialApp(home: TodoScreen()),
        ),
      );

      expect(find.text('Error loading todos'), findsOneWidget);
    });

    testWidgets('adds a todo when dialog is confirmed', (tester) async {
      when(() => mockTodoBloc.state).thenReturn(const TodoLoadSuccess());

      await tester.pumpWidget(
        BlocProvider<TodoBloc>.value(
          value: mockTodoBloc,
          child: const MaterialApp(home: TodoScreen()),
        ),
      );

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'New Task');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      verify(() => mockTodoBloc.add(const AddTodo('New Task'))).called(1);
    });
  });
}
