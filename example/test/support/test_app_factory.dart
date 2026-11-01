import 'package:depend/depend.dart';
import 'package:example/src/data/datasources/todo_database.dart';
import 'package:example/src/data/services/timestamp_id_generator.dart';
import 'package:example/src/di/app_container.dart';
import 'package:example/src/domain/entities/todo_list.dart';
import 'package:example/src/domain/services/id_generator.dart';

import 'fake_todo_database.dart';

/// The same app with a fake database: this is what a factory is for in tests.
class TestAppFactory extends DependencyFactory<AppContainer> {
  TestAppFactory(this.database, {this.failOpens = 0, this.failCreates = 0});

  final FakeTodoDatabase database;
  int failOpens;
  int failCreates;

  @override
  Future<AppContainer> create() async {
    if (failCreates > 0) {
      failCreates--;
      throw StateError('settings are broken');
    }
    return AppContainer(
      lists: const [
        TodoList(id: 'inbox', title: 'Inbox'),
        TodoList(id: 'work', title: 'Work'),
      ],
      ids: LazyGet<IdGenerator>(TimestampIdGenerator.new),
      database: LazyFutureGet<TodoDatabase>(() async {
        if (failOpens > 0) {
          failOpens--;
          throw StateError('database is locked');
        }
        return database;
      }, dispose: (database) => database.close()),
    );
  }
}
