part of 'todo_bloc.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object> get props => [];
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

  const AddTodo(this.title, this.description);

  @override
  List<Object> get props => [title, description];
}

class UpdateTodo extends TodoEvent {
  final Todo todo;

  const UpdateTodo(this.todo);

  @override
  List<Object> get props => [todo];
}

class DeleteTodo extends TodoEvent {
  final String id;

  const DeleteTodo(this.id);

  @override
  List<Object> get props => [id];
}

class DeleteTodoForever extends TodoEvent {
  final String id;

  const DeleteTodoForever(this.id);

  @override
  List<Object> get props => [id];
}

class RestoreTodo extends TodoEvent {
  final Todo todo;

  const RestoreTodo(this.todo);

  @override
  List<Object> get props => [todo];
}
