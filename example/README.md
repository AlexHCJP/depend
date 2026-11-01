# depend todo example

A todo app that shows how `depend` is meant to be used:

- **Nested scopes.** `AppContainer` lives above `MaterialApp`, so every route can reach it. `TodoContainer` is created per opened list and disposed when the user leaves it.
- **Factories.** `AppFactory` loads what the UI needs before it starts. `TodoFactory` receives only what it needs from the parent scope. Tests pass their own factory with a fake database.
- **Lazy dependencies.** `LazyFutureGet` opens the database on first use and retries after a failure. `LazyGet` creates a repository per list.
- **Disposal.** Disposing a list's scope writes a save the debounce timer has not done yet, removing the app closes the database. Watch the `debugPrint` output.

## Structure

Dependencies point inwards: `presentation` and `data` know `domain`, `domain` knows nobody. Only `di` and `app` wire the layers together.

```
lib/src/
  app/           the root widget and the app scope
  di/            containers and factories
  domain/        entities, repository interfaces, use cases
  data/          the database and repository implementations
  presentation/  cubit, pages, widgets
```

Tasks are kept in memory and lost on restart: implement `TodoDatabase` to persist them.

```bash
flutter run
flutter test
```
