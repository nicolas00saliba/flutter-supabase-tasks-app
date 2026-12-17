import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/repository_exception.dart';
import '../../domain/models/organization.dart';
import '../../domain/models/project.dart';
import '../../domain/models/task_item.dart';
import '../../domain/repositories/task_repository.dart';
import 'row_parsing.dart';

const _taskColumns =
    'id, organization_id, project_id, title, description, status, priority, updated_at';

/// Live multi-tenant adapter for the `organizations`, `projects`, and `tasks`
/// tables documented in `supabase/schema.sql`.
///
/// Every read and write is scoped by `organization_id`. Row level security in
/// that schema is what actually enforces membership; these filters keep a
/// stale client from asking for another tenant's rows.
class SupabaseTaskRepository implements TaskRepository {
  SupabaseTaskRepository(this.client);

  final SupabaseClient client;

  String _userId() {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw const RepositoryException('Sign in to load workspaces.');
    }
    return userId;
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PostgrestException catch (error) {
      throw RepositoryException(error.message);
    } on AuthException catch (error) {
      throw RepositoryException(error.message);
    } on FormatException {
      throw const RepositoryException(
        'The workspace data was not in the expected shape.',
      );
    } catch (error) {
      final raw = error.runtimeType.toString();
      final offline =
          raw.contains('Socket') ||
          raw.contains('Client') ||
          raw.contains('Http');
      throw RepositoryException(
        offline
            ? 'Offline. Reconnect to reach Supabase.'
            : 'Could not reach Supabase.',
        offline: offline,
      );
    }
  }

  @override
  Future<List<Organization>> listOrganizations() {
    return _guard(() async {
      final userId = _userId();
      final rows = await client
          .from('organizations')
          .select(
            'id, name, summary, detail, projects(count), tasks(count), organization_members!inner(user_id)',
          )
          .eq('organization_members.user_id', userId)
          .order('name');
      return [for (final row in rows) organizationFromRow(row)];
    });
  }

  @override
  Future<List<Project>> listProjects(String organizationId) {
    return _guard(() async {
      _userId();
      final rows = await client
          .from('projects')
          .select('id, organization_id, name')
          .eq('organization_id', organizationId)
          .order('name');
      return [
        for (final row in rows)
          Project(
            id: row['id'] as String,
            organizationId: row['organization_id'] as String,
            name: row['name'] as String,
          ),
      ];
    });
  }

  @override
  Future<List<TaskItem>> listTasks({
    required String organizationId,
    TaskStatus? status,
  }) {
    return _guard(() async {
      _userId();
      final filtered = client
          .from('tasks')
          .select(_taskColumns)
          .eq('organization_id', organizationId);
      final rows = status == null
          ? await filtered.order('updated_at', ascending: false)
          : await filtered
                .eq('status', status.wire)
                .order('updated_at', ascending: false);
      return [for (final row in rows) TaskItem.fromRow(row)];
    });
  }

  @override
  Future<TaskItem> createTask(TaskDraft draft) {
    return _guard(() async {
      _userId();
      final row = await client
          .from('tasks')
          .insert({
            'organization_id': draft.organizationId,
            'project_id': draft.projectId,
            'title': draft.title.trim(),
            'description': draft.description.trim(),
            'status': draft.status.wire,
            'priority': draft.priority.wire,
          })
          .select(_taskColumns)
          .single();
      return TaskItem.fromRow(row);
    });
  }

  @override
  Future<TaskItem> updateTask(TaskItem task) {
    return _guard(() async {
      _userId();
      final row = await client
          .from('tasks')
          .update(task.toUpdateRow())
          .eq('id', task.id)
          .eq('organization_id', task.organizationId)
          .select(_taskColumns)
          .single();
      return TaskItem.fromRow(row);
    });
  }
}
