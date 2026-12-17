import '../../core/errors/repository_exception.dart';
import '../../domain/models/organization.dart';
import '../../domain/models/project.dart';
import '../../domain/models/task_item.dart';
import '../../domain/repositories/task_repository.dart';
import 'demo_database.dart';

/// Optional delay or failure injected by tests. Production demo mode leaves
/// this null so every call resolves on the next microtask.
typedef RepositoryLatency = Future<void> Function(
  String operation,
  String organizationId,
);

/// In-memory workspace store. The app runs with this repository when no
/// Supabase URL and anon key are configured.
class DemoTaskRepository implements OfflineSimulatingRepository {
  DemoTaskRepository({
    DemoDatabase? database,
    this.latency,
    DateTime Function()? clock,
  }) : _db = database ?? DemoDatabase.seed(),
       _clock = clock ?? DateTime.now;

  final DemoDatabase _db;
  final RepositoryLatency? latency;
  final DateTime Function() _clock;

  @override
  bool simulateOffline = false;

  Future<void> _pace(String operation, String organizationId) async {
    final hook = latency;
    if (hook != null) await hook(operation, organizationId);
  }

  void _ensureOnline() {
    if (simulateOffline) {
      throw const RepositoryException(
        'Offline. Reconnect to load this workspace.',
        offline: true,
      );
    }
  }

  @override
  Future<List<Organization>> listOrganizations() async {
    await _pace('listOrganizations', '');
    _ensureOnline();
    return [
      for (final organization in _db.organizations)
        organization.copyWith(
          projectCount: _db.projects
              .where((project) => project.organizationId == organization.id)
              .length,
          taskCount: _db.tasks
              .where((task) => task.organizationId == organization.id)
              .length,
        ),
    ];
  }

  @override
  Future<List<Project>> listProjects(String organizationId) async {
    await _pace('listProjects', organizationId);
    _ensureOnline();
    return [
      for (final project in _db.projects)
        if (project.organizationId == organizationId) project,
    ];
  }

  @override
  Future<List<TaskItem>> listTasks({
    required String organizationId,
    TaskStatus? status,
  }) async {
    await _pace('listTasks', organizationId);
    _ensureOnline();
    final tasks = [
      for (final task in _db.tasks)
        if (task.organizationId == organizationId &&
            (status == null || task.status == status))
          task,
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return tasks;
  }

  @override
  Future<TaskItem> createTask(TaskDraft draft) async {
    await _pace('createTask', draft.organizationId);
    _ensureOnline();
    final title = draft.title.trim();
    if (title.isEmpty) {
      throw const RepositoryException('A title is required.');
    }
    final projectOk = _db.projects.any(
      (project) =>
          project.id == draft.projectId &&
          project.organizationId == draft.organizationId,
    );
    if (!projectOk) {
      throw const RepositoryException('Choose a project in this workspace.');
    }
    final created = TaskItem(
      id: 'task_${_db.sequence++}',
      organizationId: draft.organizationId,
      projectId: draft.projectId,
      title: title,
      description: draft.description.trim(),
      status: draft.status,
      priority: draft.priority,
      updatedAt: _clock().toUtc(),
    );
    _db.tasks.add(created);
    return created;
  }

  @override
  Future<TaskItem> updateTask(TaskItem task) async {
    await _pace('updateTask', task.organizationId);
    _ensureOnline();
    final index = _db.tasks.indexWhere(
      (item) =>
          item.id == task.id && item.organizationId == task.organizationId,
    );
    if (index < 0) {
      throw const RepositoryException('That task is not in this workspace.');
    }
    final saved = task.copyWith(updatedAt: _clock().toUtc());
    _db.tasks[index] = saved;
    return saved;
  }
}
