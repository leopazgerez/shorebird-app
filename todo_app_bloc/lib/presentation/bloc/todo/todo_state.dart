part of 'todo_bloc.dart';

abstract class TodoState extends Equatable {
  const TodoState();

  @override
  List<Object> get props => [];
}

class TodoInitial extends TodoState {}

class TodoLoadInProgress extends TodoState {}

class TodoLoadSuccess extends TodoState {
  final List<Todo> todos;
  final bool hasReachedMax;
  final int currentPage;

  const TodoLoadSuccess({
    this.todos = const [],
    this.hasReachedMax = false,
    this.currentPage = 0,
  });

  TodoLoadSuccess copyWith({
    List<Todo>? todos,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return TodoLoadSuccess(
      todos: todos ?? this.todos,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object> get props => [todos, hasReachedMax, currentPage];
}

class TodoLoadFailure extends TodoState {
  final String message;

  const TodoLoadFailure(this.message);

  @override
  List<Object> get props => [message];
}
