import 'dart:async';

import 'package:flutter_supabase_tasks/core/errors/repository_exception.dart';
import 'package:flutter_supabase_tasks/data/demo/demo_database.dart';
import 'package:flutter_supabase_tasks/data/demo/demo_task_repository.dart';
import 'package:flutter_supabase_tasks/domain/models/task_item.dart';
import 'package:flutter_supabase_tasks/features/board/board_banner.dart';
import 'package:flutter_supabase_tasks/features/board/task_board_controller.dart';
import 'package:flutter_test/flutter_test.dart';

/// Regression coverage for the organization-switch race.
///
/// These tests fail if the generation guard in [TaskBoardController] is
/// removed. See docs/CASE-STUDY-BUGFIX.md.
void main() {
  const clock = _fixedClock;

  Future<TaskBoardController> start({
    RepositoryLatency? latency,
    DemoTaskRepository? repository,
  }) async {
    final controller = TaskBoardController(
      repository: repository ?? DemoTaskRepository(latency: latency),
      clock: clock,
    );
    await controller.bootstrap();
    return controller;
  }

  group('organization switch races', () {
    test(
      'a late list from the previous organization does not overwrite the board',
      () async {
        final gate = Completer<void>();
        var northwindLists = 0;
        final controller = await start(
          latency: (operation, organizationId) {
            if (operation == 'listTasks' &&
                organizationId == DemoIds.northwind) {
              northwindLists += 1;
              if (northwindLists > 1) return gate.future;
            }
            return Future<void>.value();
          },
        );
        expect(controller.organizationId, DemoIds.northwind);

        final refresh = controller.refresh();
        await controller.selectOrganization(DemoIds.harbor);
        final harborIds = controller.tasks.map((task) => task.id).toList();
        expect(harborIds, isNotEmpty);
        expect(
          controller.tasks.every(
            (task) => task.organizationId == DemoIds.harbor,
          ),
          isTrue,
        );

        gate.complete();
        await refresh;

        expect(controller.organizationId, DemoIds.harbor);
        expect(controller.tasks.map((task) => task.id).toList(), harborIds);
        expect(controller.banner, isNull);
      },
    );

    test(
      'a failed optimistic update does not restore the previous organization',
      () async {
        final gate = Completer<void>();
        final controller = await start(
          latency: (operation, organizationId) {
            if (operation == 'updateTask' &&
                organizationId == DemoIds.northwind) {
              return gate.future.then((_) {
                throw const RepositoryException(
                  'The server rejected the update.',
                );
              });
            }
            return Future<void>.value();
          },
        );

        final pending = controller.setStatus(DemoIds.hero, TaskStatus.done);
        expect(
          controller.tasks.firstWhere((task) => task.id == DemoIds.hero).status,
          TaskStatus.done,
        );

        await controller.selectOrganization(DemoIds.harbor);
        final harborTitles = controller.tasks
            .map((task) => task.title)
            .toList();

        gate.complete();
        await pending;

        expect(controller.organizationId, DemoIds.harbor);
        expect(
          controller.tasks.map((task) => task.title).toList(),
          harborTitles,
        );
        expect(
          controller.tasks.every(
            (task) => task.organizationId == DemoIds.harbor,
          ),
          isTrue,
        );
        expect(controller.banner, isNull);
      },
    );

    test(
      'switching organizations drops the previous board immediately',
      () async {
        final gate = Completer<void>();
        final controller = await start(
          latency: (operation, organizationId) {
            if (operation == 'listTasks' && organizationId == DemoIds.harbor) {
              return gate.future;
            }
            return Future<void>.value();
          },
        );
        expect(controller.tasks, isNotEmpty);

        final pending = controller.selectOrganization(DemoIds.harbor);
        expect(controller.organizationId, DemoIds.harbor);
        expect(controller.tasks, isEmpty);
        expect(controller.loading, isTrue);

        gate.complete();
        await pending;

        expect(controller.tasks, isNotEmpty);
        expect(
          controller.tasks.every(
            (task) => task.organizationId == DemoIds.harbor,
          ),
          isTrue,
        );
      },
    );
  });

  test('status filter stays inside the current organization', () async {
    final controller = await start();
    controller.setStatusFilter(TaskStatus.todo);
    expect(controller.visibleTasks, isNotEmpty);
    expect(
      controller.visibleTasks.every(
        (task) =>
            task.status == TaskStatus.todo &&
            task.organizationId == DemoIds.northwind,
      ),
      isTrue,
    );
  });

  test('offline simulation keeps the snapshot and blocks creates', () async {
    final controller = await start();
    final titles = controller.tasks.map((task) => task.title).toList();
    await controller.setOfflineSimulation(true);
    expect(controller.banner?.kind, BoardBannerKind.offline);
    expect(controller.tasks.map((task) => task.title).toList(), titles);

    final saved = await controller.saveTask(
      const TaskDraft(
        organizationId: DemoIds.northwind,
        projectId: DemoIds.site,
        title: 'Should not land',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
      ),
    );
    expect(saved, isFalse);
    expect(controller.tasks.map((task) => task.title).toList(), titles);
    expect(controller.banner?.kind, BoardBannerKind.offline);
  });
}

DateTime _fixedClock() => DateTime.utc(2026, 12, 17, 12);
