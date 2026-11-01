import 'package:example/src/data/datasources/todo_database.dart';
import 'package:example/src/domain/entities/todo.dart';
import 'package:flutter/foundation.dart';

/// A database that is slow to open, like a real one.
// ponytail: keeps data in memory, tasks are lost on restart; implement
// TodoDatabase with sqflite or drift to keep them.
class InMemoryTodoDatabase implements TodoDatabase {
  InMemoryTodoDatabase._();

  final Map<String, List<Todo>> _lists = {};

  static Future<TodoDatabase> open() async {
    debugPrint('database: opening');
    await Future<void>.delayed(const Duration(seconds: 1));
    return InMemoryTodoDatabase._();
  }

  @override
  Future<List<Todo>> read(String listId) async => _lists[listId] ?? const [];

  @override
  Future<void> write(String listId, List<Todo> todos) async {
    _lists[listId] = todos;
  }

  @override
  Future<void> close() async {
    debugPrint('database: closed');
  }
}
