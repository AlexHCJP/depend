import 'package:bloc/bloc.dart';
import 'package:example/src/domain/entities/todo.dart';
import 'package:example/src/domain/services/id_generator.dart';
import 'package:example/src/domain/usecases/get_todos.dart';
import 'package:example/src/domain/usecases/save_todos.dart';
import 'package:example/src/presentation/cubit/todo_filter.dart';
import 'package:example/src/presentation/cubit/todo_state.dart';

class TodoCubit extends Cubit<TodoState> {
  TodoCubit({
    required GetTodos getTodos,
    required SaveTodos saveTodos,
    required IdGenerator ids,
  })  : _getTodos = getTodos,
        _saveTodos = saveTodos,
        _ids = ids,
        super(const TodoState());

  final GetTodos _getTodos;
  final SaveTodos _saveTodos;
  final IdGenerator _ids;

  Future<void> load() async {
    emit(const TodoState());
    try {
      final todos = await _getTodos();
      if (!isClosed) emit(TodoState(loading: false, todos: todos));
    } catch (error) {
      if (!isClosed) emit(TodoState(loading: false, error: error));
    }
  }

  void add(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _update([...state.todos, Todo(id: _ids.next(), title: trimmed)]);
  }

  void toggle(Todo todo) => _update([
        for (final item in state.todos)
          if (item.id == todo.id) item.toggled() else item,
      ]);

  /// Returns the position of the removed task, so [restore] can put it back.
  int remove(Todo todo) {
    final index = state.todos.indexWhere((item) => item.id == todo.id);
    _update([...state.todos]..removeAt(index));
    return index;
  }

  void restore(Todo todo, int index) {
    // The list may have shrunk since the task was removed.
    final position = index.clamp(0, state.todos.length);
    _update([...state.todos]..insert(position, todo));
  }

  void clearCompleted() =>
      _update(state.todos.where((todo) => !todo.done).toList());

  void setFilter(TodoFilter filter) => emit(
        TodoState(loading: false, todos: state.todos, filter: filter),
      );

  void _update(List<Todo> todos) {
    emit(TodoState(loading: false, todos: todos, filter: state.filter));
    _saveTodos(todos);
  }
}
