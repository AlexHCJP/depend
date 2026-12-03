import 'package:example/src/presentation/cubit/todo_cubit.dart';
import 'package:example/src/presentation/cubit/todo_state.dart';
import 'package:example/src/presentation/widgets/error_view.dart';
import 'package:example/src/presentation/widgets/todo_content.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class TodoPage extends StatelessWidget {
  const TodoPage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) => BlocBuilder<TodoCubit, TodoState>(
        builder: (context, state) {
          final cubit = context.read<TodoCubit>();
          return Scaffold(
            appBar: AppBar(
              title: Text(title),
              actions: [
                if (state.hasDone)
                  IconButton(
                    tooltip: 'Clear completed',
                    icon: const Icon(Icons.delete_sweep),
                    onPressed: cubit.clearCompleted,
                  ),
              ],
            ),
            body: switch (state) {
              TodoState(loading: true) => const Center(
                  child: CircularProgressIndicator(),
                ),
              TodoState(:final error?) => ErrorView(
                  error: error,
                  onRetry: cubit.load,
                ),
              _ => TodoContent(state: state),
            },
          );
        },
      );
}
