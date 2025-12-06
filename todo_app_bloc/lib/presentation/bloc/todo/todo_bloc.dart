import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/todo.dart';
import '../../../domain/repositories/todo_repository.dart';

part 'todo_event.dart';
part 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final TodoRepository _todoRepository;
  bool _showingTrash = false;

  TodoBloc({required TodoRepository todoRepository})
    : _todoRepository = todoRepository,
      super(TodoInitial()) {
    on<LoadTodos>(_onLoadTodos);
    on<AddTodo>(_onAddTodo);
    on<UpdateTodo>(_onUpdateTodo);
    on<DeleteTodo>(_onDeleteTodo);
    on<DeleteTodoForever>(_onDeleteTodoForever);
    on<RestoreTodo>(_onRestoreTodo);
  }

  Future<void> _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) async {
    _showingTrash = event.showDeleted;
    emit(TodoLoadInProgress());
    await _loadData(emit);
  }

  Future<void> _onAddTodo(AddTodo event, Emitter<TodoState> emit) async {
    try {
      final newTodo = Todo(
        id: '',
        title: event.title,
        description: event.description,
      );

      await Future.delayed(const Duration(milliseconds: 500));
      await _todoRepository.addTodo(newTodo);

      event.completer?.complete();
      await _loadData(emit);
    } catch (e) {
      event.completer?.completeError(e);
    }
  }

  Future<void> _onUpdateTodo(UpdateTodo event, Emitter<TodoState> emit) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      await _todoRepository.updateTodo(event.todo);
      event.completer?.complete();
      await _loadData(emit);
    } catch (e) {
      event.completer?.completeError(e);
    }
  }

  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    try {
      await _todoRepository.deleteTodo(event.id);
      event.completer?.complete();
      await _loadData(emit);
    } catch (e) {
      event.completer?.completeError(e);
      emit(TodoLoadFailure(e.toString()));
    }
  }

  Future<void> _onDeleteTodoForever(
    DeleteTodoForever event,
    Emitter<TodoState> emit,
  ) async {
    try {
      await _todoRepository.deleteTodoForever(event.id);
      event.completer?.complete();
      await _loadData(emit);
    } catch (e) {
      event.completer?.completeError(e);
      emit(TodoLoadFailure(e.toString()));
    }
  }

  Future<void> _onRestoreTodo(
    RestoreTodo event,
    Emitter<TodoState> emit,
  ) async {
    try {
      final restoredTodo = event.todo.copyWith(isDeleted: false);
      await _todoRepository.updateTodo(restoredTodo);
      event.completer?.complete();
      await _loadData(emit);
    } catch (e) {
      event.completer?.completeError(e);
      emit(TodoLoadFailure(e.toString()));
    }
  }

  Future<void> _loadData(Emitter<TodoState> emit) async {
    try {
      final allTodos = await _todoRepository.getTodos(limit: 20, offset: 0);
      final filteredTodos = allTodos
          .where((t) => t.isDeleted == _showingTrash)
          .toList();
      final hasReachedMax = filteredTodos.length < 20;
      emit(TodoLoadSuccess(
        todos: filteredTodos,
        hasReachedMax: hasReachedMax,
        currentPage: 0,
      ));
    } catch (e) {
      emit(TodoLoadFailure(e.toString()));
    }
  }
}
