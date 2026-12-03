import 'package:example/src/domain/entities/todo.dart';
import 'package:material_ui/material_ui.dart';

class TodoTile extends StatelessWidget {
  const TodoTile({
    required this.todo,
    required this.onToggle,
    required this.onDelete,
    super.key,
  });

  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
        controlAffinity: ListTileControlAffinity.leading,
        value: todo.done,
        onChanged: (_) => onToggle(),
        title: Text(
          todo.title,
          style: todo.done
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        secondary: IconButton(
          tooltip: 'Delete ${todo.title}',
          icon: const Icon(Icons.close),
          onPressed: onDelete,
        ),
      );
}
