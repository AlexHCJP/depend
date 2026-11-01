import 'dart:async';

import 'package:depend/depend.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _Container extends DependencyContainer {
  int disposeCount = 0;

  @override
  void dispose() {
    disposeCount++;
    super.dispose();
  }
}

class _Factory extends DependencyFactory<_Container> {
  final created = <_Container>[];
  Completer<void>? gate;

  @override
  Future<_Container> create() async {
    final container = _Container();
    created.add(container);
    await gate?.future;
    return container;
  }
}

class _SyncThrowFactory extends DependencyFactory<_Container> {
  @override
  _Container create() => throw StateError('sync failure');
}

class _Child extends StatefulWidget {
  const _Child();

  static int initCount = 0;

  @override
  State<_Child> createState() => _ChildState();
}

class _ChildState extends State<_Child> {
  @override
  void initState() {
    super.initState();
    _Child.initCount++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  testWidgets('parent rebuild keeps the container and the subtree state', (
    tester,
  ) async {
    final factory = _Factory();
    _Child.initCount = 0;
    Widget scope() => DependencyScope<_Container, _Factory>(
      factory: factory,
      builder: (_) => const _Child(),
    );

    await tester.pumpWidget(scope());
    await tester.pumpAndSettle();
    await tester.pumpWidget(scope());
    await tester.pumpAndSettle();

    expect(factory.created, hasLength(1));
    expect(factory.created.single.disposeCount, 0);
    expect(_Child.initCount, 1);
  });

  testWidgets('a new factory instance does not recreate the container', (
    tester,
  ) async {
    final first = _Factory();
    final second = _Factory();

    await tester.pumpWidget(
      DependencyScope<_Container, _Factory>(
        factory: first,
        builder: (_) => const SizedBox(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      DependencyScope<_Container, _Factory>(
        factory: second,
        builder: (_) => const SizedBox(),
      ),
    );
    await tester.pumpAndSettle();

    expect(first.created.single.disposeCount, 0);
    expect(second.created, isEmpty);
  });

  testWidgets('a new key disposes the old container and creates a new one', (
    tester,
  ) async {
    final factory = _Factory();
    Widget scope(int id) => DependencyScope<_Container, _Factory>(
      key: ValueKey(id),
      factory: factory,
      builder: (_) => const SizedBox(),
    );

    await tester.pumpWidget(scope(1));
    await tester.pumpAndSettle();
    await tester.pumpWidget(scope(2));
    await tester.pumpAndSettle();

    expect(factory.created, hasLength(2));
    expect(factory.created.first.disposeCount, 1);
    expect(factory.created.last.disposeCount, 0);
  });

  testWidgets('unmount disposes the container exactly once', (tester) async {
    final factory = _Factory();

    await tester.pumpWidget(
      DependencyScope<_Container, _Factory>(
        factory: factory,
        builder: (_) => const SizedBox(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    expect(factory.created.single.disposeCount, 1);
  });

  testWidgets('container finished after unmount is disposed', (tester) async {
    final factory = _Factory()..gate = Completer<void>();

    await tester.pumpWidget(
      DependencyScope<_Container, _Factory>(
        factory: factory,
        builder: (_) => const SizedBox(),
      ),
    );
    await tester.pumpWidget(const SizedBox());
    factory.gate!.complete();
    await tester.pumpAndSettle();

    expect(factory.created.single.disposeCount, 1);
  });

  testWidgets('sync throw in create reaches errorBuilder', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DependencyScope<_Container, _SyncThrowFactory>(
          factory: _SyncThrowFactory(),
          builder: (_) => const SizedBox(),
          errorBuilder: (_) => const Text('failed'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('failed'), findsOneWidget);
  });
}
