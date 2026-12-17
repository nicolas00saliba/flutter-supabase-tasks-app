import '../models/organization.dart';
import '../models/project.dart';
import '../models/task_item.dart';

/// Workspace-scoped access to organizations, projects, and tasks.
///
/// Implementations must not return rows from an organization other than the
/// one requested. Callers that can receive overlapping responses (the board
/// controller) still guard against stale results.
abstract interface class TaskRepository {
  Future<List<Organization>> listOrganizations();

  Future<List<Project>> listProjects(String organizationId);

  Future<List<TaskItem>> listTasks({
    required String organizationId,
    TaskStatus? status,
  });

  Future<TaskItem> createTask(TaskDraft draft);

  Future<TaskItem> updateTask(TaskItem task);
}

/// Demo-only hook so the sample app can show an offline banner without a
/// device network stack. The Supabase repository does not implement this.
abstract interface class OfflineSimulatingRepository implements TaskRepository {
  bool get simulateOffline;
  set simulateOffline(bool value);
}
