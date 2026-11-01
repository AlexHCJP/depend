import 'package:example/src/domain/entities/todo.dart';

/// Reads and saves the tasks of one list.
abstract interface class TodoRepository {
  Future<List<Todo>> load();
  void save(List<Todo> todos);
}
