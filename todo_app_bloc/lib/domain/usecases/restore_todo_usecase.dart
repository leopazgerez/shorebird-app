import '../entities/todo.dart';
import '../repositories/todo_repository.dart';
import 'base/usecase.dart';

class RestoreTodoUseCase implements UseCase<void, RestoreTodoParams> {
  final TodoRepository repository;

  RestoreTodoUseCase(this.repository);

  @override
  Future<void> call(RestoreTodoParams params) async {
    final restoredTodo = params.todo.copyWith(isDeleted: false);
    await repository.updateTodo(restoredTodo);
  }
}

class RestoreTodoParams {
  final Todo todo;

  const RestoreTodoParams(this.todo);
}
