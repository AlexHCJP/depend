import 'package:example/src/presentation/cubit/todo_filter.dart';
import 'package:material_ui/material_ui.dart';

class TodoFilterBar extends StatelessWidget {
  const TodoFilterBar({
    required this.activeCount,
    required this.filter,
    required this.onChanged,
    super.key,
  });

  final int activeCount;
  final TodoFilter filter;
  final ValueChanged<TodoFilter> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(child: Text('$activeCount active')),
            SegmentedButton<TodoFilter>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: TodoFilter.all, label: Text('All')),
                ButtonSegment(value: TodoFilter.active, label: Text('Active')),
                ButtonSegment(value: TodoFilter.done, label: Text('Done')),
              ],
              selected: {filter},
              onSelectionChanged: (selected) => onChanged(selected.single),
            ),
          ],
        ),
      );
}
