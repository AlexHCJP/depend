import 'package:example/src/presentation/cubit/todo_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class AddTodoField extends StatefulWidget {
  const AddTodoField({super.key});

  @override
  State<AddTodoField> createState() => _AddTodoFieldState();
}

class _AddTodoFieldState extends State<AddTodoField> {
  final _controller = TextEditingController();

  void _submit() {
    context.read<TodoCubit>().add(_controller.text);
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: TextField(
          controller: _controller,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: 'What needs to be done?',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              tooltip: 'Add task',
              icon: const Icon(Icons.add),
              onPressed: _submit,
            ),
          ),
        ),
      );
}
