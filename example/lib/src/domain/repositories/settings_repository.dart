import 'package:example/src/domain/entities/todo_list.dart';

/// Provides what the app needs before it can show anything.
abstract interface class SettingsRepository {
  Future<List<TodoList>> loadLists();
}
