import 'package:example/src/data/datasources/todo_database.dart';
import 'package:example/src/domain/entities/todo.dart';

class FakeTodoDatabase implements TodoDatabase {
  final data = <String, List<Todo>>{};
  bool closed = false;

  @override
  Future<List<Todo>> read(String listId) async => data[listId] ?? const [];

  @override
  Future<void> write(String listId, List<Todo> todos) async {
    data[listId] = todos;
  }

  @override
  Future<void> close() async => closed = true;
}
