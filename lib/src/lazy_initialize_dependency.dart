/// Something that holds a lazily created object and can release it.
///
/// Implemented by [LazyGet] and [LazyFutureGet].
abstract interface class LazyDisposable {
  /// Releases the created object, if there is one.
  void dispose();
}

/// A simple class for lazy initialization of dependencies.
/// This class allows you to define a factory function that will be called only when the instance is accessed for the first time.
/// Example usage:
/// ```dart
/// final lazyService = LazyGet(() => ApiService());
/// // The ApiService instance is not created yet.
/// final serviceInstance = container.lazyService.instance; // Now the ApiService is created.
/// ```
class LazyGet<T> implements LazyDisposable {
  /// Creates a [LazyGet] instance with the provided factory function.
  /// The factory function will be called only when the instance is accessed for the first time.
  /// Example usage:
  /// ```dart
  /// final lazyService = LazyGet(() => ApiService());
  /// // The ApiService instance is not created yet.
  /// final serviceInstance = container.lazyService.instance; // Now the ApiService is created.
  /// ```
  LazyGet(this._factory, {void Function(T instance)? dispose})
    : _dispose = dispose;

  final T Function() _factory;
  final void Function(T instance)? _dispose;
  T? _instance;

  /// Returns the instance of the dependency. If the instance has not been created yet, it will be created using the factory function.
  ///
  /// A `null` result is not cached: the factory runs again on the next access.
  T get instance => _instance ??= _factory();

  /// Passes the created instance to the `dispose` callback and forgets it.
  ///
  /// Does nothing if there is no instance, so it is safe to call repeatedly.
  /// The next [instance] access creates a new one, which has to be disposed
  /// again.
  @override
  void dispose() {
    final instance = _instance;
    _instance = null;
    if (instance != null) _dispose?.call(instance);
  }
}

/// Like [LazyGet], but creates a new object on every [instance] access.
///
/// Nothing is cached, so there is nothing to dispose: whoever reads
/// [instance] owns the object it gets.
/// ```dart
/// final createForm = TransientGet(() => FormController());
/// final a = container.createForm.instance;
/// final b = container.createForm.instance; // a different FormController
/// ```
class TransientGet<T> {
  /// Creates a [TransientGet] that calls [_factory] on every [instance] access.
  const TransientGet(this._factory);

  final T Function() _factory;

  /// Returns a new instance created by the factory function.
  T get instance => _factory();
}

/// Like [LazyFutureGet], but loads a new object on every [instance] access.
///
/// Nothing is cached, so there is nothing to dispose: whoever reads
/// [instance] owns the object it gets.
/// ```dart
/// final connect = TransientFutureGet(Connection.open);
/// final a = await container.connect.instance;
/// final b = await container.connect.instance; // a different Connection
/// ```
class TransientFutureGet<T> {
  /// Creates a [TransientFutureGet] that calls [_factory] on every
  /// [instance] access.
  const TransientFutureGet(this._factory);

  final Future<T> Function() _factory;

  /// Returns a [Future] of a new instance created by the factory function.
  ///
  /// A synchronous throw in the factory comes back as a failed [Future].
  Future<T> get instance => Future.sync(_factory);
}

/// A simple class for lazy initialization of dependencies that are created asynchronously.
/// This class allows you to define a factory function that returns a [Future],
/// which will be awaited only when the instance is accessed for the first time.
/// Example usage:
/// ```dart
/// final lazyService = LazyFutureGet(() async => await ApiService().init());
/// // The ApiService instance is not created yet.
/// final serviceInstance = await container.lazyService.instance; // Now the ApiService is created.
/// ```
class LazyFutureGet<T> implements LazyDisposable {
  /// Creates a [LazyFutureGet] instance with the provided factory function.
  /// The factory function should return a [Future] that will be awaited when the instance is accessed for the first time.
  /// Example usage:
  /// ```dart
  /// final lazyService = LazyFutureGet(() async => await ApiService().init());
  /// // The ApiService instance is not created yet.
  /// final serviceInstance = await container.lazyService.instance; // Now the ApiService is created.
  /// ```
  LazyFutureGet(this._factory, {void Function(T instance)? dispose})
    : _dispose = dispose;

  final Future<T> Function() _factory;
  final void Function(T instance)? _dispose;
  Future<T>? _future;

  /// Returns a [Future] that resolves to the instance of the dependency. If the instance has not been created yet, it will be created using the factory function.
  Future<T> get instance => _future ??= _load();

  Future<T> _load() {
    late final Future<T> future;
    // ignore: join_return_with_assignment
    future = Future.sync(_factory)
        .catchError((Object error, StackTrace stackTrace) {
          if (identical(_future, future)) _future = null;
          Error.throwWithStackTrace(error, stackTrace);
        });
    return future;
  }

  /// Passes the instance to the `dispose` callback and forgets it.
  ///
  /// The callback runs asynchronously: after the load finishes if it is still
  /// in progress, and not at all if the load fails. Safe to call repeatedly.
  /// The next [instance] access loads a new one, which has to be disposed
  /// again.
  @override
  void dispose() {
    if (_dispose != null) _future?.then<void>(_dispose, onError: (Object _) {});
    _future = null;
  }
}
