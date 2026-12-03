import 'package:example/src/app/todo_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_todo_database.dart';
import 'support/test_app_factory.dart';

Future<void> _openInbox(WidgetTester tester, TestAppFactory factory) async {
  await tester.pumpWidget(TodoApp(factory: factory));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Inbox'));
  await tester.pumpAndSettle();
}

Future<void> _add(WidgetTester tester, String title) async {
  await tester.enterText(find.byType(TextField), title);
  await tester.tap(find.byTooltip('Add task'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('adds a task and ignores a blank one', (tester) async {
    await _openInbox(tester, TestAppFactory(FakeTodoDatabase()));
    expect(find.text('No tasks yet'), findsOneWidget);

    await _add(tester, '   ');
    expect(find.text('No tasks yet'), findsOneWidget);

    await _add(tester, 'Buy milk');
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('1 active'), findsOneWidget);
  });

  testWidgets('filters by status and clears completed', (tester) async {
    await _openInbox(tester, TestAppFactory(FakeTodoDatabase()));
    await _add(tester, 'Buy milk');
    await _add(tester, 'Call mom');
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Buy milk'));
    await tester.pumpAndSettle();
    expect(find.text('1 active'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Call mom'), findsNothing);

    await tester.tap(find.text('Active'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsNothing);
    expect(find.text('Call mom'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear completed'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsNothing);
    expect(find.text('Call mom'), findsOneWidget);
  });

  testWidgets('undo restores a deleted task at its position', (tester) async {
    await _openInbox(tester, TestAppFactory(FakeTodoDatabase()));
    await _add(tester, 'First');
    await _add(tester, 'Second');

    await tester.tap(find.byTooltip('Delete First'));
    await tester.pumpAndSettle();
    expect(find.text('First'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    final titles = tester
        .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
        .map((tile) => (tile.title! as Text).data);
    expect(titles, ['First', 'Second']);
  });

  testWidgets('tasks are still there after reopening a list', (tester) async {
    await _openInbox(tester, TestAppFactory(FakeTodoDatabase()));
    await _add(tester, 'Buy milk');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inbox'));
    await tester.pumpAndSettle();

    expect(find.text('Buy milk'), findsOneWidget);
  });

  testWidgets('disposing the scope writes a save the timer has not done yet', (
    tester,
  ) async {
    final database = FakeTodoDatabase();
    await _openInbox(tester, TestAppFactory(database));
    await tester.enterText(find.byType(TextField), 'Buy milk');
    await tester.tap(find.byTooltip('Add task'));
    await tester.pump();
    expect(database.data, isEmpty);

    // No route animation here: the timer gets no time to fire on its own.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();

    expect(database.data['inbox']!.single.title, 'Buy milk');
  });

  testWidgets('lists do not share tasks', (tester) async {
    await _openInbox(tester, TestAppFactory(FakeTodoDatabase()));
    await _add(tester, 'Buy milk');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();

    expect(find.text('Buy milk'), findsNothing);
    expect(find.text('No tasks yet'), findsOneWidget);
  });

  testWidgets('a failed database open can be retried', (tester) async {
    await _openInbox(tester, TestAppFactory(FakeTodoDatabase(), failOpens: 1));
    expect(find.textContaining('database is locked'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('No tasks yet'), findsOneWidget);
  });

  testWidgets('a failed app scope can be retried', (tester) async {
    final factory = TestAppFactory(FakeTodoDatabase(), failCreates: 1);
    await tester.pumpWidget(TodoApp(factory: factory));
    await tester.pumpAndSettle();
    expect(find.textContaining('settings are broken'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Inbox'), findsOneWidget);
  });

  testWidgets('removing the app closes the database', (tester) async {
    final database = FakeTodoDatabase();
    await _openInbox(tester, TestAppFactory(database));

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    expect(database.closed, isTrue);
  });
}
