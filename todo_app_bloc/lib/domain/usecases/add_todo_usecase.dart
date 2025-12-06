import '../../core/errors/exceptions.dart';
import '../entities/todo.dart';
import '../repositories/todo_repository.dart';
import 'base/usecase.dart';

class AddTodoUseCase implements UseCase<void, AddTodoParams> {
  final TodoRepository repository;

  AddTodoUseCase(this.repository);

  @override
  Future<void> call(AddTodoParams params) async {
    // ValidaciÃ³n de negocio
    if (params.title.trim().isEmpty) {
      throw const ValidationException('El tÃ­tulo no puede estar vacÃ­o');
    }

    if (params.title.length > 100) {
      throw const ValidationException(
        'El tÃ­tulo no puede exceder 100 caracteres',
      );
    }

    if (params.description.length > 500) {
      throw const ValidationException(
        'La descripciÃ³n no puede exceder 500 caracteres',
      );
    }

    final todo = Todo(
      id: '', // El repository genera el ID
      title: params.title.trim(),
      description: params.description.trim(),
    );

    await repository.addTodo(todo);
  }
}

class AddTodoParams {
  final String title;
  final String description;

  const AddTodoParams({
    required this.title,
    this.description = '',
  });
}
