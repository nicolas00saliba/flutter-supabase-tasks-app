import 'package:flutter_supabase_tasks/core/errors/repository_exception.dart';
import 'package:flutter_supabase_tasks/data/demo/demo_database.dart';
import 'package:flutter_supabase_tasks/data/demo/demo_task_repository.dart';
import 'package:flutter_supabase_tasks/domain/models/task_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('listTasks stays inside the requested organization', () async {
    final repository = DemoTaskRepository();
    final tasks = await repository.listTasks(organizationId: DemoIds.harbor);
    expect(tasks, isNotEmpty);
    expect(
      tasks.every((task) => task.organizationId == DemoIds.harbor),
      isTrue,
    );
    expect(
      tasks.map((task) => task.title),
      contains('Confirm the vendor shortlist'),
    );
    expect(
      tasks.map((task) => task.title),
      isNot(contains('Rewrite the homepage hero')),
    );
  });

  test('status filter is applied inside that organization', () async {
    final repository = DemoTaskRepository();
    final tasks = await repository.listTasks(
      organizationId: DemoIds.northwind,
      status: TaskStatus.done,
    );
    expect(tasks, isNotEmpty);
    expect(tasks.every((task) => task.status == TaskStatus.done), isTrue);
    expect(
      tasks.every((task) => task.organizationId == DemoIds.northwind),
      isTrue,
    );
  });

  test('updateTask does not write a task into another organization', () async {
    final repository = DemoTaskRepository();
    final northwind = await repository.listTasks(
      organizationId: DemoIds.northwind,
    );
    final hero = northwind.firstWhere((task) => task.id == DemoIds.hero);
    final impostor = TaskItem(
      id: hero.id,
      organizationId: DemoIds.harbor,
      projectId: DemoIds.vendor,
      title: hero.title,
      description: hero.description,
      status: TaskStatus.done,
      priority: hero.priority,
      updatedAt: hero.updatedAt,
    );

    expect(
      () => repository.updateTask(impostor),
      throwsA(isA<RepositoryException>()),
    );

    final again = await repository.listTasks(organizationId: DemoIds.northwind);
    expect(
      again.firstWhere((task) => task.id == DemoIds.hero).status,
      TaskStatus.todo,
    );
  });

  test('createTask rejects a project from another organization', () async {
    final repository = DemoTaskRepository();
    expect(
      () => repository.createTask(
        const TaskDraft(
          organizationId: DemoIds.harbor,
          projectId: DemoIds.site,
          title: 'Cross-tenant draft',
          status: TaskStatus.todo,
          priority: TaskPriority.high,
        ),
      ),
      throwsA(isA<RepositoryException>()),
    );
  });
}
