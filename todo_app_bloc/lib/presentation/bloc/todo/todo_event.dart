part of 'todo_bloc.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodos extends TodoEvent {
  final bool showDeleted;

  const LoadTodos({this.showDeleted = false});

  @override
  List<Object> get props => [showDeleted];
}

class AddTodo extends TodoEvent {
  final String title;
  final String description;
  final Completer<void>? completer;

  const AddTodo(this.title, this.description, {this.completer});

  @override
  List<Object?> get props => [title, description, completer];
}

class UpdateTodo extends TodoEvent {
  final Todo todo;
  final Completer<void>? completer;

  const UpdateTodo(this.todo, {this.completer});

  @override
  List<Object?> get props => [todo, completer];
}

class DeleteTodo extends TodoEvent {
  final String id;

  final Completer<void>? completer;

  const DeleteTodo(this.id, {this.completer});

  @override
  List<Object?> get props => [id, completer];
}

class DeleteTodoForever extends TodoEvent {
  final String id;
  final Completer<void>? completer;

  const DeleteTodoForever(this.id, {this.completer});

  @override
  List<Object?> get props => [id, completer];
}

class RestoreTodo extends TodoEvent {
  final Todo todo;
  final Completer<void>? completer;

  const RestoreTodo(this.todo, {this.completer});

  @override
  List<Object?> get props => [todo, completer];
}
