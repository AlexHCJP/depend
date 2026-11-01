import 'package:example/src/domain/entities/todo.dart';
import 'package:example/src/domain/repositories/todo_repository.dart';

class SaveTodos {
  const SaveTodos(this._repository);

  final TodoRepository _repository;

  void call(List<Todo> todos) => _repository.save(todos);
}
