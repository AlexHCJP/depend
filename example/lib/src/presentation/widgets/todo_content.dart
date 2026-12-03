import 'package:example/src/domain/entities/todo.dart';
import 'package:example/src/presentation/cubit/todo_cubit.dart';
import 'package:example/src/presentation/cubit/todo_state.dart';
import 'package:example/src/presentation/widgets/add_todo_field.dart';
import 'package:example/src/presentation/widgets/todo_filter_bar.dart';
import 'package:example/src/presentation/widgets/todo_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The input, the filters and the tasks of a loaded list.
class TodoContent extends StatelessWidget {
  const TodoContent({required this.state, super.key});

  final TodoState state;

  void _delete(BuildContext context, Todo todo) {
    final cubit = context.read<TodoCubit>();
    final index = cubit.remove(todo);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${todo.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.restore(todo, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TodoCubit>();
    final visible = state.visible;
    return Column(
      children: [
        const AddTodoField(),
        TodoFilterBar(
          activeCount: state.activeCount,
          filter: state.filter,
          onChanged: cubit.setFilter,
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: Text(
                    state.todos.isEmpty ? 'No tasks yet' : 'Nothing here',
                  ),
                )
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final todo = visible[index];
                    return TodoTile(
                      key: ValueKey(todo.id),
                      todo: todo,
                      onToggle: () => cubit.toggle(todo),
                      onDelete: () => _delete(context, todo),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
