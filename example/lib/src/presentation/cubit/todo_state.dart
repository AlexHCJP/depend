import 'package:example/src/domain/entities/todo.dart';
import 'package:example/src/presentation/cubit/todo_filter.dart';

class TodoState {
  const TodoState({
    this.loading = true,
    this.error,
    this.todos = const [],
    this.filter = TodoFilter.all,
  });

  final bool loading;
  final Object? error;
  final List<Todo> todos;
  final TodoFilter filter;

  int get activeCount => todos.where((todo) => !todo.done).length;

  bool get hasDone => todos.any((todo) => todo.done);

  List<Todo> get visible => switch (filter) {
        TodoFilter.all => todos,
        TodoFilter.active => todos.where((todo) => !todo.done).toList(),
        TodoFilter.done => todos.where((todo) => todo.done).toList(),
      };
}
