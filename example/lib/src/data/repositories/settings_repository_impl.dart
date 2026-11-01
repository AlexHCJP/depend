import 'package:example/src/domain/entities/todo_list.dart';
import 'package:example/src/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  @override
  Future<List<TodoList>> loadLists() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return const [
      TodoList(id: 'inbox', title: 'Inbox'),
      TodoList(id: 'work', title: 'Work'),
    ];
  }
}
