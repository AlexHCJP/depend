import 'package:depend/depend.dart';
import 'package:example/src/data/datasources/in_memory_todo_database.dart';
import 'package:example/src/data/repositories/settings_repository_impl.dart';
import 'package:example/src/data/services/timestamp_id_generator.dart';
import 'package:example/src/di/app_container.dart';
import 'package:example/src/domain/services/id_generator.dart';
import 'package:example/src/domain/usecases/get_todo_lists.dart';

class AppFactory extends DependencyFactory<AppContainer> {
  @override
  Future<AppContainer> create() async {
    final lists = await GetTodoLists(SettingsRepositoryImpl())();
    return AppContainer(
      lists: lists,
      ids: LazyGet<IdGenerator>(TimestampIdGenerator.new),
      database: LazyFutureGet(
        InMemoryTodoDatabase.open,
        dispose: (database) => database.close(),
      ),
    );
  }
}
