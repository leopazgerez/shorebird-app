import '../../core/errors/exceptions.dart';
import '../entities/todo.dart';
import '../repositories/todo_repository.dart';
import 'base/usecase.dart';

class UpdateTodoUseCase implements UseCase<void, UpdateTodoParams> {
  final TodoRepository repository;

  UpdateTodoUseCase(this.repository);

  @override
  Future<void> call(UpdateTodoParams params) async {
    // ValidaciÃ³n de negocio
    if (params.todo.title.trim().isEmpty) {
      throw const ValidationException('El tÃ­tulo no puede estar vacÃ­o');
    }

    if (params.todo.title.length > 100) {
      throw const ValidationException(
        'El tÃ­tulo no puede exceder 100 caracteres',
      );
    }

    if (params.todo.description.length > 500) {
      throw const ValidationException(
        'La descripciÃ³n no puede exceder 500 caracteres',
      );
    }

    await repository.updateTodo(params.todo);
  }
}

class UpdateTodoParams {
  final Todo todo;

  const UpdateTodoParams(this.todo);
}
