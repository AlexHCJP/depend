import 'package:example/src/domain/entities/todo.dart';

/// Stores tasks. An interface, so tests can replace it through the factory.
abstract interface class TodoDatabase {
  Future<List<Todo>> read(String listId);
  Future<void> write(String listId, List<Todo> todos);
  Future<void> close();
}
