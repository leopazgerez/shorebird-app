import '../repositories/todo_repository.dart';
import 'base/usecase.dart';

class DeleteTodoUseCase implements UseCase<void, DeleteTodoParams> {
  final TodoRepository repository;

  DeleteTodoUseCase(this.repository);

  @override
  Future<void> call(DeleteTodoParams params) async {
    await repository.deleteTodo(params.id);
  }
}

class DeleteTodoParams {
  final String id;

  const DeleteTodoParams(this.id);
}
