import 'package:depend/depend.dart';
import 'package:example/src/data/datasources/todo_database.dart';
import 'package:example/src/domain/entities/todo_list.dart';
import 'package:example/src/domain/services/id_generator.dart';

/// Lives as long as the app.
class AppContainer extends DependencyContainer {
  AppContainer({
    required this.lists,
    required this.ids,
    required this.database,
  });

  /// Loaded by the factory: the UI needs it right away.
  final List<TodoList> lists;

  /// Created on first use, nothing to release.
  final LazyGet<IdGenerator> ids;

  /// Opened on first use, closed with the container.
  final LazyFutureGet<TodoDatabase> database;

  @override
  void dispose() {
    database.dispose();
    ids.dispose();
    super.dispose();
  }
}
