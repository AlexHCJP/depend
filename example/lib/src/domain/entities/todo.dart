/// A single task.
class Todo {
  const Todo({required this.id, required this.title, this.done = false});

  final String id;
  final String title;
  final bool done;

  Todo toggled() => Todo(id: id, title: title, done: !done);
}
