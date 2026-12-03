import 'package:depend/depend.dart';
import 'package:example/src/di/app_container.dart';
import 'package:example/src/di/app_factory.dart';
import 'package:example/src/presentation/pages/home_page.dart';
import 'package:example/src/presentation/widgets/error_view.dart';
import 'package:material_ui/material_ui.dart';

/// The root of the app. Two nested scopes:
///
/// - `AppContainer` above `MaterialApp`, so every route can reach it. It owns
///   the database.
/// - `TodoContainer` in the route of an opened list (see `HomePage`). It is
///   disposed when the user leaves the list.
class TodoApp extends StatefulWidget {
  const TodoApp({this.factory, super.key});

  /// Replaces the dependencies, used by tests.
  final DependencyFactory<AppContainer>? factory;

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  late final DependencyFactory<AppContainer> _factory =
      widget.factory ?? AppFactory();

  // A new key gives the scope a new state, which runs the factory again.
  int _attempt = 0;

  // The placeholder and the error are above the main MaterialApp, so they
  // need their own.
  static Widget _app(Widget home) => MaterialApp(
        title: 'depend todo',
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        home: home,
      );

  @override
  Widget build(BuildContext context) =>
      DependencyScope<AppContainer, DependencyFactory<AppContainer>>(
        key: ValueKey(_attempt),
        factory: _factory,
        placeholder: _app(
          const Scaffold(body: Center(child: CircularProgressIndicator())),
        ),
        errorBuilder: (error) => _app(
          Scaffold(
            body: ErrorView(
              error: error,
              onRetry: () => setState(() => _attempt++),
            ),
          ),
        ),
        builder: (context) => _app(const HomePage()),
      );
}
