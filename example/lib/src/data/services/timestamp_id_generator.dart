import 'package:example/src/domain/services/id_generator.dart';

class TimestampIdGenerator implements IdGenerator {
  int _next = 0;

  @override
  String next() => '${DateTime.now().microsecondsSinceEpoch}-${_next++}';
}
