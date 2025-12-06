import '../entities/todo.dart';
import '../repositories/todo_repository.dart';
import 'base/usecase.dart';

class GetTodosUseCase implements UseCase<List<Todo>, GetTodosParams> {
  final TodoRepository repository;

  GetTodosUseCase(this.repository);

  @override
  Future<List<Todo>> call(GetTodosParams params) async {
    final todos = await repository.getTodos(
      limit: params.limit,
      offset: params.offset,
    );

    // Filtrar por estado de borrado
    var filtered = todos.where((t) => t.isDeleted == params.showDeleted);

    // Aplicar bÃºsqueda si existe
    if (params.searchQuery != null && params.searchQuery!.isNotEmpty) {
      final query = params.searchQuery!.toLowerCase();
      filtered = filtered.where((todo) {
        return todo.title.toLowerCase().contains(query) ||
            todo.description.toLowerCase().contains(query);
      });
    }

    // Aplicar filtro por estado completado
    if (params.filterCompleted != null) {
      filtered = filtered.where((t) => t.isCompleted == params.filterCompleted);
    }

    return filtered.toList();
  }
}

class GetTodosParams {
  final bool showDeleted;
  final String? searchQuery;
  final bool? filterCompleted;
  final int? limit;
  final int? offset;

  const GetTodosParams({
    this.showDeleted = false,
    this.searchQuery,
    this.filterCompleted,
    this.limit,
    this.offset,
  });
}
