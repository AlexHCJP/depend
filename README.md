![Logo](screenshots/depend-frame.png)
![Frame](screenshots/contributors.png)

<div align="center">
  <a href="https://pub.dev/packages/depend">
    <img src="https://img.shields.io/pub/v/depend?label=Pub&logo=dart" alt="Pub Package" />
  </a>
  <a href="https://pub.dev/packages/depend">
    <img src="https://img.shields.io/pub/likes/depend?style=flat&logo=dart&label=Likes" alt="Pub Likes" />
  </a>
  <a href="https://pub.dev/packages/depend/score">
    <img src="https://img.shields.io/pub/points/depend?label=Score&logo=dart" alt="Pub Score" />
  </a>
  <a href="https://pub.dev/packages/depend">
    <img src="https://img.shields.io/pub/dm/depend?style=flat&color=blue&logo=dart&label=Downloads" alt="Pub Monthly Downloads" />
  </a>
  <a href="https://github.com/bangertstudio-kz/depend">
    <img src="https://img.shields.io/github/stars/bangertstudio-kz/depend?style=flat&logo=github&colorB=deeppink&label=Stars" alt="Star on Github" />
  </a>
  <a href="https://github.com/bangertstudio-kz/depend">
    <img src="https://img.shields.io/github/forks/bangertstudio-kz/depend?color=orange&label=Forks&logo=github" alt="Forks on Github" />
  </a>
  <a href="https://github.com/bangertstudio-kz/depend/graphs/contributors">
    <img src="https://img.shields.io/github/contributors/bangertstudio-kz/depend?style=flat&logo=github&colorB=yellow&label=Contributors" alt="Contributors" />
  </a>
  <a href="https://github.com/bangertstudio-kz/depend/issues">
    <img src="https://img.shields.io/github/issues/bangertstudio-kz/depend?label=Issues&logo=github&color=purple" alt="Issues" />
  </a>
  <a href="https://github.com/bangertstudio-kz/depend/actions/workflows/checkout.yml">
    <img src="https://github.com/bangertstudio-kz/depend/actions/workflows/checkout.yml/badge.svg" alt="Build Status" />
  </a>
  <a href="https://codecov.io/gh/AlexHCJP/depend">
    <img src="https://img.shields.io/codecov/c/github/AlexHCJP/depend?label=Coverage&logo=codecov" alt="Coverage" />
  </a>
  <a href="https://github.com/bangertstudio-kz/depend">
    <img src="https://img.shields.io/github/languages/code-size/bangertstudio-kz/depend?logo=github&color=blue&label=Size" alt="Code size" />
  </a>
  <a href="https://github.com/bangertstudio-kz/depend/blob/HEAD/LICENSE">
    <img src="https://img.shields.io/github/license/bangertstudio-kz/depend?label=License&color=red&logo=Leanpub" alt="License" />
  </a>
  <a href="https://pub.dev/packages/depend">
    <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux-blue.svg?logo=flutter" alt="Platform" />
  </a>
</div>

`depend` is a library for dependency management in Flutter applications. It provides a convenient way to initialize and access services and repositories via `InheritedWidget`.

---

## Features 🚀

- **Dependency Initialization:** Prepare all dependencies before the app launches.
- **Global Access:** Access dependencies from anywhere in the widget tree.
- **Parent Dependencies Support:** Easily create nested or connected dependencies.
- **Ease of Use:** Integrate the library into existing code with minimal changes.

---

## Table of Contents

- [Features 🚀](#features-)
- [Table of Contents](#table-of-contents)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
  - [Example 1: Simple Initialization](#example-1-simple-initialization)
    - [Step 1: Define the Dependency](#step-1-define-the-dependency)
    - [Step 2: Define the DependencyFactory](#step-2-define-the-dependencyfactory)
    - [Step 3: Use `DependencyScope`](#step-3-use-dependencyscope)
    - [Step 4: Access the Dependency in a Widget](#step-4-access-the-dependency-in-a-widget)
  - [Example 2: `DependencyProvider`](#example-2-dependencyprovider)
  - [Example 3: `DependencyScope`](#example-3-dependencyscope)
  - [Example 4: Lazy Initialization](#example-4-lazy-initialization)
    - [Using `LazyGet` for Synchronous Dependencies](#using-lazyget-for-synchronous-dependencies)
    - [Using `LazyFutureGet` for Asynchronous Dependencies](#using-lazyfutureget-for-asynchronous-dependencies)
    - [Using `TransientGet` for a New Object on Every Access](#using-transientget-for-a-new-object-on-every-access)
    - [Using `TransientFutureGet` for a New Async Object on Every Access](#using-transientfutureget-for-a-new-async-object-on-every-access)
    - [Disposing Lazy Dependencies](#disposing-lazy-dependencies)
- [Example App](#example-app)
- [Migration Guide](#migration-guide)
- [Code Coverage](#code-coverage)

---

## Installation

Add the library to the `pubspec.yaml` of your project:

```yaml
dependencies:
  depend: ^latest_version
```

Install the dependencies:

```bash
flutter pub get
```

---

## Usage Examples

### Example 1: Simple Initialization

#### Step 1: Define the Dependency

Create a class that extends `DependencyContainer` and initialize your dependencies:

```dart
class RootContainer extends DependencyContainer {
  final ApiService apiService;

  RootContainer({required this.apiService});


  void dispose() {
    apiService.dispose();
  }
}
```


#### Step 2: Define the DependencyFactory

Create a class that extends `DependencyContainer` and initialize your dependencies:

```dart
class RootDependencyFactory extends DependencyFactory<RootContainer> {
  
  Future<RootContainer> create() async {
    return RootContainer(
      apiService: await ApiService.initialize(),
    );
  }
  
  // or

  RootContainer create() {
     return RootContainer(
        apiService: ApiService.initialize(),
     );
  }
}
```

#### Step 3: Use `DependencyScope`

Wrap your app in a `DependencyScope` to provide dependencies:

```dart
void main() {
  runApp(
    DependencyScope<RootContainer, RootFactory>(
       factory: RootFactory(), 
       placeholder: const Center(child: CircularProgressIndicator()), 
       builder: (BuildContext context) => const MyApp(),
    ),
  );
}
```

#### Step 4: Access the Dependency in a Widget

You can now access the dependency using `DependencyProvider` anywhere in the widget tree:

```dart
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final apiService = DependencyProvider.of<RootContainer>(context).apiService;

    return FutureBuilder(
      future: apiService.getData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        } else if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        return Text('Data: ${snapshot.data}');
      },
    );
  }
}
```

---

### Example 2: `DependencyProvider`

```dart
final RootContainer dep = await RootFactory().create();

DependencyProvider<RootContainer>(
  dependency: dep,
  builder: () => YourWidget(),
  // or
  child: YourWidget(),
)

class YourWidget extends StatelessWidget {
  @override
  Widget build(BuildContext) {
    root = DependencyProvider.of<RootContainer>(context);
    ...
  }
}
```

### Example 3: `DependencyScope`

```dart
DependencyScope<RootContainer, RootFactory>(
      factory: RootFactory(),
      builder: (BuildContext context) => Text('Inject'),
      placeholder: Text('Placeholder'),
      errorBuilder: (Object? error) => Text('Error'),
    ),
```

The scope creates the container once and disposes it when removed. Rebuilds keep it, so `factory: RootFactory()` inside `build` is safe. To get a new container, change the key: `key: ValueKey(userId)`.

---

### Example 4: Lazy Initialization

The library provides `LazyGet` and `LazyFutureGet` classes for lazy initialization of services. Dependencies are created only when they are first accessed, which improves application startup time. `TransientGet` and `TransientFutureGet` create a new object on every access instead.

#### Using `LazyGet` for Synchronous Dependencies

```dart
class RootContainer extends DependencyContainer {
  RootContainer({required this.apiService});

  // Service will be created only when accessed for the first time
  final LazyGet<ApiService> apiService;
}

class RootFactory extends DependencyFactory<RootContainer> {
  @override
  RootContainer create() => RootContainer(
    apiService: LazyGet(ApiService.new),
  );
}

// Usage in widgets
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final container = DependencyProvider.of<RootContainer>(context);

    // ApiService is created only at this moment
    final api = container.apiService.instance;

    return Text('Service initialized: $api');
  }
}
```

A factory that returns `null` runs again on the next access: `LazyGet` caches only non-null values.

#### Using `LazyFutureGet` for Asynchronous Dependencies

```dart
class RootContainer extends DependencyContainer {
  RootContainer({required this.database});

  final LazyFutureGet<DatabaseService> database;
}

class RootFactory extends DependencyFactory<RootContainer> {
  @override
  RootContainer create() => RootContainer(
    database: LazyFutureGet(DatabaseService.initialize),
  );
}
```

Read it in a widget that keeps the `Future` between builds, or from your logic:

```dart
final database = await container.database.instance;
```

Concurrent reads share one load. If the load fails, the next `instance` access tries again.

#### Using `TransientGet` for a New Object on Every Access

`LazyGet` is a lazy singleton: it creates one object and returns it every time. `TransientGet` caches nothing: every `instance` read calls the factory and returns a new object.

```dart
class RootContainer extends DependencyContainer {
  RootContainer({required this.formController});

  final TransientGet<FormController> formController;
}

class RootFactory extends DependencyFactory<RootContainer> {
  @override
  RootContainer create() => RootContainer(
    formController: TransientGet(FormController.new),
  );
}

final a = container.formController.instance;
final b = container.formController.instance; // a different FormController
```

`TransientGet` has no `dispose()`: the container does not keep the objects it hands out, so whoever reads `instance` owns the object and disposes it.

#### Using `TransientFutureGet` for a New Async Object on Every Access

The async counterpart of `TransientGet`: every `instance` read calls the factory and returns a `Future` of a new object.

```dart
class RootContainer extends DependencyContainer {
  RootContainer({required this.connection});

  final TransientFutureGet<Connection> connection;
}

class RootFactory extends DependencyFactory<RootContainer> {
  @override
  RootContainer create() => RootContainer(
    connection: TransientFutureGet(Connection.open),
  );
}

final a = await container.connection.instance;
final b = await container.connection.instance; // a different Connection
```

Concurrent reads do not share a load: each one calls the factory. A failed load is not remembered, so the next read tries again. Like `TransientGet`, it has no `dispose()`.

#### Disposing Lazy Dependencies

Pass a `dispose` callback and call `dispose()` on each lazy field from the container:

```dart
class RootContainer extends DependencyContainer {
  RootContainer({required this.database, required this.apiService});

  final LazyFutureGet<DatabaseService> database;
  final LazyGet<ApiService> apiService;

  @override
  void dispose() {
    // Dispose dependents first.
    apiService.dispose();
    database.dispose();
    super.dispose();
  }
}

class RootFactory extends DependencyFactory<RootContainer> {
  @override
  RootContainer create() => RootContainer(
    apiService: LazyGet(ApiService.new, dispose: (api) => api.close()),
    database: LazyFutureGet(
      DatabaseService.initialize,
      dispose: (database) => database.close(),
    ),
  );
}
```

- If nothing was created, the factory is not called and the callback does not run.
- Calling `dispose()` twice closes the object once.
- `LazyFutureGet` runs the callback asynchronously. If the load is still in progress, the object is closed as soon as it finishes.
- The next `instance` access after `dispose()` creates a new object, which has to be disposed again.

**Benefits of Lazy Initialization:**

- **Faster App Startup:** Dependencies are created only when needed
- **Memory Optimization:** Unused services don't consume memory
- **Flexible Initialization:** You can control when heavy operations are performed
- **Simple API:** Easy to use with both sync and async dependencies


## Example App

[`example/`](example) is a todo app with nested scopes, lazy dependencies, Clean Architecture layers and widget tests that replace dependencies through a factory.

## Codecov

![Codecov](https://codecov.io/gh/AlexHCJP/depend/graphs/sunburst.svg?token=TSI47H2TO4)