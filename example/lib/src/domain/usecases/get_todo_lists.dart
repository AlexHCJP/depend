import 'package:example/src/domain/entities/todo_list.dart';
import 'package:example/src/domain/repositories/settings_repository.dart';

class GetTodoLists {
  const GetTodoLists(this._repository);

  final SettingsRepository _repository;

  Future<List<TodoList>> call() => _repository.loadLists();
}
