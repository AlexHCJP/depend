import 'dart:async';

import 'package:depend/depend.dart';
import 'package:flutter_test/flutter_test.dart';

class _Service {
  _Service() {
    initCount++;
  }

  int initCount = 0;
}

class _AsyncService {
  _AsyncService(this.name);

  final String name;

  static Future<_AsyncService> init(String name) async => _AsyncService(name);
}

int _make() => 1;

void main() {
  group('TransientFutureGet', () {
    test('не вызывает фабрику до первого обращения', () {
      var calls = 0;
      TransientFutureGet(() async => ++calls);

      expect(calls, 0);
    });

    test('загружает новый объект при каждом обращении', () async {
      var calls = 0;
      final transient = TransientFutureGet(() async {
        calls++;
        return _Service();
      });

      final a = await transient.instance;
      final b = await transient.instance;

      expect(calls, 2);
      expect(identical(a, b), isFalse);
    });

    test('одновременные обращения не делят загрузку', () async {
      var calls = 0;
      final transient = TransientFutureGet(() async {
        calls++;
        return _Service();
      });

      final results = await Future.wait([
        transient.instance,
        transient.instance,
      ]);

      expect(calls, 2);
      expect(identical(results[0], results[1]), isFalse);
    });

    test('ошибка не запоминается, следующее обращение пробует снова', () async {
      var fail = true;
      final transient = TransientFutureGet(() async {
        if (fail) throw StateError('boom');
        return _Service();
      });

      await expectLater(transient.instance, throwsStateError);
      fail = false;
      expect(await transient.instance, isA<_Service>());
    });

    test('синхронный throw в фабрике приходит как упавший Future', () async {
      final transient = TransientFutureGet<int>(() => throw StateError('boom'));

      late Future<int> future;
      expect(() => future = transient.instance, returnsNormally);
      await expectLater(future, throwsStateError);
    });
  });

  group('TransientGet', () {
    test('не вызывает фабрику до первого обращения', () {
      var calls = 0;
      TransientGet(() => ++calls);

      expect(calls, 0);
    });

    test('создаёт новый объект при каждом обращении', () {
      var calls = 0;
      final transient = TransientGet(() {
        calls++;
        return _Service();
      });

      final a = transient.instance;
      final b = transient.instance;

      expect(calls, 2);
      expect(identical(a, b), isFalse);
    });

    test('пробрасывает ошибку фабрики и пробует снова', () {
      var fail = true;
      final transient = TransientGet(() {
        if (fail) throw StateError('boom');
        return _Service();
      });

      expect(() => transient.instance, throwsStateError);
      fail = false;
      expect(transient.instance, isA<_Service>());
    });

    test('работает с nullable типом', () {
      final values = [null, 1];
      var i = 0;
      final transient = TransientGet<int?>(() => values[i++]);

      expect(transient.instance, isNull);
      expect(transient.instance, 1);
    });

    test('const-конструктор с одной фабрикой даёт равные объекты', () {
      expect(
        identical(const TransientGet(_make), const TransientGet(_make)),
        isTrue,
      );
    });
  });

  group('LazyGet', () {
    test('не вызывает фабрику до первого обращения', () {
      var callCount = 0;

      final lazy = LazyGet(() {
        callCount++;
        return _Service();
      });

      // Фабрика ещё не вызвана
      expect(callCount, 0);

      lazy.instance;

      // Фабрика вызвана один раз
      expect(callCount, 1);
    });

    test('возвращает один и тот же экземпляр при повторных обращениях', () {
      final lazy = LazyGet(_Service.new);

      final first = lazy.instance;
      final second = lazy.instance;
      final third = lazy.instance;

      expect(identical(first, second), isTrue);
      expect(identical(second, third), isTrue);
    });

    test('не создаёт объект более одного раза', () {
      var callCount = 0;

      final lazy = LazyGet(() {
        callCount++;
        return _Service();
      });

      for (var i = 0; i < 3; i++) {
        lazy.instance;
      }

      expect(callCount, 1);
    });

    test('возвращает корректное значение из фабрики', () {
      final lazy = LazyGet(_Service.new);

      expect(lazy.instance, isA<_Service>());
      expect(lazy.instance.initCount, 1);
    });
  });

  group('LazyFutureGet', () {
    test('не вызывает фабрику до первого обращения', () async {
      var callCount = 0;

      final lazy = LazyFutureGet(() async {
        callCount++;
        return _AsyncService.init('test');
      });

      // Фабрика ещё не вызвана
      expect(callCount, 0);

      await lazy.instance;

      // Фабрика вызвана один раз
      expect(callCount, 1);
    });

    test(
      'возвращает один и тот же экземпляр при повторных обращениях',
      () async {
        final lazy = LazyFutureGet(() async => _AsyncService.init('singleton'));

        final first = await lazy.instance;
        final second = await lazy.instance;

        expect(identical(first, second), isTrue);
      },
    );

    test(
      'не создаёт объект более одного раза при последовательных вызовах',
      () async {
        var callCount = 0;

        final lazy = LazyFutureGet(() async {
          callCount++;
          return _AsyncService.init('test');
        });

        await lazy.instance;
        await lazy.instance;
        await lazy.instance;

        expect(callCount, 1);
      },
    );

    test('параллельные вызовы используют один и тот же Future', () async {
      var callCount = 0;

      final lazy = LazyFutureGet(() async {
        callCount++;
        return _AsyncService.init('parallel');
      });

      // Несколько одновременных обращений — фабрика должна вызваться только один раз
      final results = await Future.wait([
        lazy.instance,
        lazy.instance,
        lazy.instance,
      ]);

      expect(callCount, 1);
      expect(results.every((s) => identical(s, results.first)), isTrue);
    });

    test('возвращает корректное значение из фабрики', () async {
      final lazy = LazyFutureGet(() async => _AsyncService.init('my-service'));

      final service = await lazy.instance;

      expect(service, isA<_AsyncService>());
      expect(service.name, 'my-service');
    });
  });

  group('LazyGet dispose', () {
    test('повторяет создание, если фабрика упала', () {
      var calls = 0;
      final lazy = LazyGet<int>(() {
        if (++calls == 1) throw StateError('first call fails');
        return 42;
      });

      expect(() => lazy.instance, throwsStateError);
      expect(lazy.instance, 42);
    });

    test('не вызывает фабрику, если объект не создавали', () {
      var calls = 0;
      var disposed = 0;
      LazyGet<int>(() => ++calls, dispose: (_) => disposed++).dispose();

      expect(calls, 0);
      expect(disposed, 0);
    });

    test('повторный dispose не закрывает объект второй раз', () {
      var disposed = 0;
      final lazy = LazyGet<int>(() => 1, dispose: (_) => disposed++);

      expect(lazy.instance, 1);
      lazy
        ..dispose()
        ..dispose();

      expect(disposed, 1);
    });

    test('исключение в dispose не приводит к повторному закрытию', () {
      var disposed = 0;
      final lazy = LazyGet<int>(
        () => 1,
        dispose: (_) {
          disposed++;
          throw StateError('dispose failed');
        },
      );

      expect(lazy.instance, 1);
      expect(lazy.dispose, throwsStateError);
      lazy.dispose();

      expect(disposed, 1);
    });

    test('после dispose создаёт объект заново', () {
      var calls = 0;
      final lazy = LazyGet<int>(() => ++calls);

      expect(lazy.instance, 1);
      lazy.dispose();

      expect(lazy.instance, 2);
    });
  });

  group('LazyFutureGet dispose', () {
    test('кэширует null', () async {
      var calls = 0;
      final lazy = LazyFutureGet<int?>(() async {
        calls++;
        return null;
      });

      await lazy.instance;
      await lazy.instance;

      expect(calls, 1);
    });

    test('повторяет загрузку после ошибки', () async {
      var calls = 0;
      final lazy = LazyFutureGet<int>(() async {
        if (++calls == 1) throw StateError('first call fails');
        return 42;
      });

      await expectLater(lazy.instance, throwsStateError);
      expect(await lazy.instance, 42);
    });

    test('повторяет загрузку после синхронного исключения', () async {
      var calls = 0;
      final lazy = LazyFutureGet<int>(() {
        if (++calls == 1) throw StateError('first call fails');
        return Future.value(42);
      });

      await expectLater(lazy.instance, throwsStateError);
      expect(await lazy.instance, 42);
    });

    test('не вызывает фабрику, если объект не создавали', () async {
      var calls = 0;
      var disposed = 0;
      LazyFutureGet<int>(
        () async => ++calls,
        dispose: (_) => disposed++,
      ).dispose();
      await pumpEventQueue();

      expect(calls, 0);
      expect(disposed, 0);
    });

    test('закрывает объект, загрузка которого шла во время dispose', () async {
      final gate = Completer<int>();
      final disposed = <int>[];
      final lazy = LazyFutureGet<int>(() => gate.future, dispose: disposed.add);

      final loading = lazy.instance;
      lazy.dispose();
      gate.complete(1);
      await loading;
      await pumpEventQueue();

      expect(disposed, [1]);
    });

    test('повторный dispose не закрывает объект второй раз', () async {
      final disposed = <int>[];
      final lazy = LazyFutureGet<int>(() async => 1, dispose: disposed.add);

      await lazy.instance;
      lazy
        ..dispose()
        ..dispose();
      await pumpEventQueue();

      expect(disposed, [1]);
    });

    test('после dispose загружает объект заново', () async {
      var calls = 0;
      final lazy = LazyFutureGet<int>(() async => ++calls);

      expect(await lazy.instance, 1);
      lazy.dispose();

      expect(await lazy.instance, 2);
    });

    test('упавшая старая загрузка не сбрасывает новую', () async {
      final first = Completer<int>();
      final loads = [first.future, Future.value(2)];
      var calls = 0;
      final lazy = LazyFutureGet<int>(() => loads[calls++]);

      final failing = lazy.instance;
      lazy.dispose();
      final current = lazy.instance;
      first.completeError(StateError('old load failed'));
      await expectLater(failing, throwsStateError);

      expect(identical(lazy.instance, current), isTrue);
      expect(calls, 2);
    });

    test('упавшая загрузка не вызывает dispose', () async {
      var disposed = 0;
      final lazy = LazyFutureGet<int>(
        () async => throw StateError('load failed'),
        dispose: (_) => disposed++,
      );

      final failing = lazy.instance;
      lazy.dispose();
      await expectLater(failing, throwsStateError);
      await pumpEventQueue();

      expect(disposed, 0);
    });
  });

  test('LazyGet и LazyFutureGet закрываются через LazyDisposable', () async {
    final disposed = <int>[];
    final sync = LazyGet<int>(() => 1, dispose: disposed.add);
    final future = LazyFutureGet<int>(() async => 2, dispose: disposed.add);

    expect(sync.instance, 1);
    await future.instance;
    for (final lazy in <LazyDisposable>[sync, future]) {
      lazy.dispose();
    }
    await pumpEventQueue();

    expect(disposed, [1, 2]);
  });
}
