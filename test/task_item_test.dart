import 'package:flutter_supabase_tasks/domain/models/task_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('row mapping keeps the multi-tenant wire values', () {
    final task = TaskItem.fromRow({
      'id': 'task_1',
      'organization_id': 'org_1',
      'project_id': 'proj_1',
      'title': 'Ship the board',
      'description': null,
      'status': 'in_progress',
      'priority': 'high',
      'updated_at': '2026-12-16T18:30:00Z',
    });

    expect(task.organizationId, 'org_1');
    expect(task.description, isEmpty);
    expect(task.status, TaskStatus.inProgress);
    expect(task.priority, TaskPriority.high);
    expect(task.updatedAt, DateTime.utc(2026, 12, 16, 18, 30));
    expect(task.toInsertRow()['status'], 'in_progress');
    expect(task.toUpdateRow().containsKey('organization_id'), isFalse);
    expect(task.toUpdateRow()['priority'], 'high');
  });

  test('unknown status and priority values are rejected', () {
    expect(() => TaskStatus.parse('archived'), throwsFormatException);
    expect(() => TaskPriority.parse('urgent'), throwsFormatException);
  });
}
