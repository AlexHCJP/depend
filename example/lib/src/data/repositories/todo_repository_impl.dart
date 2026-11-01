import 'dart:async';

import 'package:depend/depend.dart';
import 'package:example/src/data/datasources/todo_database.dart';
import 'package:example/src/domain/entities/todo.dart';
import 'package:example/src/domain/repositories/todo_repository.dart';
import 'package:flutter/foundation.dart';

/// Saves are debounced, so [dispose] matters: it writes the last change if the
/// scope goes away before the timer fires.
class TodoRepositoryImpl implements TodoRepository {
  TodoRepositoryImpl(this._database, this._listId);

  static const _saveDelay = Duration(milliseconds: 300);

  final LazyFutureGet<TodoDatabase> _database;
  final String _listId;

  Timer? _timer;
  List<Todo>? _unsaved;

  /// The first call opens the database. If that fails, the next call retries.
  @override
  Future<List<Todo>> load() async {
    final database = await _database.instance;
    return database.read(_listId);
  }

  @override
  void save(List<Todo> todos) {
    _unsaved = todos;
    _timer?.cancel();
    _timer = Timer(_saveDelay, _flush);
  }

  void _flush() {
    final todos = _unsaved;
    if (todos == null) return;
    _unsaved = null;
    unawaited(
      _database.instance.then((database) => database.write(_listId, todos)),
    );
  }

  void dispose() {
    _timer?.cancel();
    _flush();
    debugPrint('repository($_listId): disposed');
  }
}
