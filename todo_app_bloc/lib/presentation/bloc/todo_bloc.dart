import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/domain/repositories/todo_repository.dart';

part 'todo_event.dart';
part 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final TodoRepository _todoRepository;

  TodoBloc({required TodoRepository todoRepository})
    : _todoRepository = todoRepository,
      super(TodoInitial()) {
    on<LoadTodos>(_onLoadTodos);
    on<AddTodo>(_onAddTodo);
    on<UpdateTodo>(_onUpdateTodo);
    on<DeleteTodo>(_onDeleteTodo);
  }

  Future<void> _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) async {
    emit(TodoLoadInProgress());
    try {
      final todos = await _todoRepository.getTodos();
      emit(TodoLoadSuccess(todos));
    } catch (e) {
      emit(TodoLoadFailure(e.toString()));
    }
  }

  Future<void> _onAddTodo(AddTodo event, Emitter<TodoState> emit) async {
    if (state is TodoLoadSuccess) {
      try {
        final newTodo = Todo(id: '', title: event.title);
        await _todoRepository.addTodo(newTodo);
        final todos = await _todoRepository.getTodos();
        emit(TodoLoadSuccess(todos));
      } catch (e) {
        emit(TodoLoadFailure(e.toString()));
      }
    }
  }

  Future<void> _onUpdateTodo(UpdateTodo event, Emitter<TodoState> emit) async {
    if (state is TodoLoadSuccess) {
      try {
        await _todoRepository.updateTodo(event.todo);
        final todos = await _todoRepository.getTodos();
        emit(TodoLoadSuccess(todos));
      } catch (e) {
        emit(TodoLoadFailure(e.toString()));
      }
    }
  }

  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    if (state is TodoLoadSuccess) {
      try {
        await _todoRepository.deleteTodo(event.id);
        final todos = await _todoRepository.getTodos();
        emit(TodoLoadSuccess(todos));
      } catch (e) {
        emit(TodoLoadFailure(e.toString()));
      }
    }
  }
}
