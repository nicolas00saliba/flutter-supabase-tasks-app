import 'package:flutter_supabase_tasks/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_supabase_tasks/core/config/app_config.dart';
import 'package:flutter_supabase_tasks/data/demo/demo_database.dart';
import 'package:flutter_supabase_tasks/data/demo/demo_task_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpBoard(
    WidgetTester tester, {
    Size size = const Size(1440, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TasksApp(
        config: const AppConfig.demo(),
        repository: DemoTaskRepository(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('board shows the sample workspace and the demonstration label', (
    tester,
  ) async {
    await pumpBoard(tester);
    expect(find.text('TASKBOARD'), findsOneWidget);
    expect(
      find.text('Demonstration project. Sample data, not client work.'),
      findsOneWidget,
    );
    expect(find.text('Northwind Studio'), findsOneWidget);
    expect(find.text('Rewrite the homepage hero'), findsOneWidget);
    expect(find.text('Art-direct the spring lookbook'), findsOneWidget);
    expect(find.text('File the type licenses'), findsOneWidget);
  });

  testWidgets('status filter hides other lanes', (tester) async {
    await pumpBoard(tester);
    await tester.tap(find.byKey(const Key('filter-done')));
    await tester.pumpAndSettle();
    expect(find.text('Rewrite the homepage hero'), findsNothing);
    expect(find.text('File the type licenses'), findsOneWidget);
  });

  testWidgets('organization switcher replaces the board', (tester) async {
    await pumpBoard(tester);
    await tester.tap(find.byKey(const Key('org-switcher-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('org-sheet')), findsOneWidget);
    expect(find.text('Harbor & Co.'), findsWidgets);
    await tester.tap(find.byKey(const Key('org-option-${DemoIds.harbor}')));
    await tester.pumpAndSettle();
    expect(find.text('Confirm the vendor shortlist'), findsOneWidget);
    expect(find.text('Rewrite the homepage hero'), findsNothing);
  });

  testWidgets('create task adds a card to the board', (tester) async {
    await pumpBoard(tester);
    await tester.tap(find.byKey(const Key('new-task-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      'Schedule the critique',
    );
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pumpAndSettle();
    expect(find.text('Schedule the critique'), findsOneWidget);
  });

  testWidgets('completing a task moves it to the done lane', (tester) async {
    await pumpBoard(tester);
    await tester.tap(find.byKey(const Key('complete-${DemoIds.hero}')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('column-done')),
        matching: find.text('Rewrite the homepage hero'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('offline toggle shows the banner and keeps the board', (
    tester,
  ) async {
    await pumpBoard(tester);
    await tester.tap(find.byKey(const Key('offline-toggle')));
    await tester.pumpAndSettle();
    expect(find.textContaining('last snapshot'), findsOneWidget);
    expect(find.text('Rewrite the homepage hero'), findsOneWidget);
  });

  testWidgets('board lays out on a phone width', (tester) async {
    await pumpBoard(tester, size: const Size(390, 844));
    expect(find.text('TASKBOARD'), findsOneWidget);
    expect(find.text('Rewrite the homepage hero'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
