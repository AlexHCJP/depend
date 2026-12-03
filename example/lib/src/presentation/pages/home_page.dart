import 'package:depend/depend.dart';
import 'package:example/src/di/app_container.dart';
import 'package:example/src/di/todo_container.dart';
import 'package:example/src/di/todo_factory.dart';
import 'package:example/src/domain/entities/todo_list.dart';
import 'package:example/src/presentation/cubit/todo_cubit.dart';
import 'package:example/src/presentation/pages/todo_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _open(BuildContext context, TodoList list) {
    final app = context.depend<AppContainer>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        // A scope per route: the container is created when the list opens and
        // disposed when the route is gone.
        builder: (_) => DependencyScope<TodoContainer, TodoFactory>(
          factory: TodoFactory(app.database, list.id),
          placeholder: const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          builder: (context) {
            final todo = context.depend<TodoContainer>();
            return BlocProvider(
              create: (_) => TodoCubit(
                getTodos: todo.getTodos.instance,
                saveTodos: todo.saveTodos.instance,
                ids: app.ids.instance,
              )..load(),
              child: TodoPage(title: list.title),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lists = context.depend<AppContainer>().lists;
    return Scaffold(
      appBar: AppBar(title: const Text('Lists')),
      body: ListView(
        children: [
          for (final list in lists)
            ListTile(
              leading: const Icon(Icons.checklist),
              title: Text(list.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(context, list),
            ),
        ],
      ),
    );
  }
}
