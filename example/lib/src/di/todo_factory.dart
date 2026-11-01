import 'package:depend/depend.dart';
import 'package:example/src/data/datasources/todo_database.dart';
import 'package:example/src/data/repositories/todo_repository_impl.dart';
import 'package:example/src/di/todo_container.dart';
import 'package:example/src/domain/usecases/get_todos.dart';
import 'package:example/src/domain/usecases/save_todos.dart';

/// Receives only what it needs from the parent scope.
class TodoFactory extends DependencyFactory<TodoContainer> {
  TodoFactory(this._database, this._listId);

  final LazyFutureGet<TodoDatabase> _database;
  final String _listId;

  @override
  TodoContainer create() {
    final repository = LazyGet(
      () => TodoRepositoryImpl(_database, _listId),
      dispose: (repository) => repository.dispose(),
    );
    return TodoContainer(
      repository: repository,
      getTodos: LazyGet(() => GetTodos(repository.instance)),
      saveTodos: LazyGet(() => SaveTodos(repository.instance)),
    );
  }
}
