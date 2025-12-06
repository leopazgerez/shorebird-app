import '../repositories/todo_repository.dart';
import 'base/usecase.dart';

class DeleteTodoForeverUseCase implements UseCase<void, DeleteTodoForeverParams> {
  final TodoRepository repository;

  DeleteTodoForeverUseCase(this.repository);

  @override
  Future<void> call(DeleteTodoForeverParams params) async {
    await repository.deleteTodoForever(params.id);
  }
}

class DeleteTodoForeverParams {
  final String id;

  const DeleteTodoForeverParams(this.id);
}
