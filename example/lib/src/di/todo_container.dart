import 'package:depend/depend.dart';
import 'package:example/src/data/repositories/todo_repository_impl.dart';
import 'package:example/src/domain/usecases/get_todos.dart';
import 'package:example/src/domain/usecases/save_todos.dart';

/// Lives while one list is open. Every opened list gets its own instance.
class TodoContainer extends DependencyContainer {
  TodoContainer({
    required this.repository,
    required this.getTodos,
    required this.saveTodos,
  });

  final LazyGet<TodoRepositoryImpl> repository;
  final LazyGet<GetTodos> getTodos;
  final LazyGet<SaveTodos> saveTodos;

  @override
  void dispose() {
    saveTodos.dispose();
    getTodos.dispose();
    repository.dispose();
    super.dispose();
  }
}
