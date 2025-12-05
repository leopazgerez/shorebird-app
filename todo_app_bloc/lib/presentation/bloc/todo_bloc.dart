import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/domain/repositories/todo_repository.dart';

part 'todo_event.dart';
part 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final TodoRepository _todoRepository;
  bool _showingTrash = false; // Keep track of current view context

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
      await _todoRepository.addTodo(newTodo);
      await _loadData(emit);
    } catch (e) {
      emit(TodoLoadFailure(e.toString()));
    }
  }

  Future<void> _onUpdateTodo(UpdateTodo event, Emitter<TodoState> emit) async {
    try {
      await _todoRepository.updateTodo(event.todo);
      await _loadData(emit);
    } catch (e) {
      emit(TodoLoadFailure(e.toString()));
    }
  }

  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    try {
      await _todoRepository.deleteTodo(event.id);
      await _loadData(emit);
    } catch (e) {
      emit(TodoLoadFailure(e.toString()));
    }
  }

  Future<void> _onDeleteTodoForever(
    DeleteTodoForever event,
    Emitter<TodoState> emit,
  ) async {
    try {
      await _todoRepository.deleteTodoForever(event.id);
      await _loadData(emit);
    } catch (e) {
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
      await _loadData(emit);
    } catch (e) {
      emit(TodoLoadFailure(e.toString()));
    }
  }

  Future<void> _loadData(Emitter<TodoState> emit) async {
    try {
      final allTodos = await _todoRepository.getTodos();
      final filteredTodos = allTodos
          .where((t) => t.isDeleted == _showingTrash)
          .toList();
      emit(TodoLoadSuccess(filteredTodos));
    } catch (e) {
      emit(TodoLoadFailure(e.toString()));
    }
  }
}
