enum TaskStatus {
  todo('todo', 'To do'),
  inProgress('in_progress', 'In progress'),
  done('done', 'Done');

  const TaskStatus(this.wire, this.label);

  final String wire;
  final String label;

  static TaskStatus parse(String value) {
    for (final status in TaskStatus.values) {
      if (status.wire == value) return status;
    }
    throw FormatException('Unknown task status: $value');
  }
}

enum TaskPriority {
  low('low', 'Low'),
  medium('medium', 'Medium'),
  high('high', 'High');

  const TaskPriority(this.wire, this.label);

  final String wire;
  final String label;

  static TaskPriority parse(String value) {
    for (final priority in TaskPriority.values) {
      if (priority.wire == value) return priority;
    }
    throw FormatException('Unknown task priority: $value');
  }
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.organizationId,
    required this.projectId,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.updatedAt,
  });

  final String id;
  final String organizationId;
  final String projectId;
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime updatedAt;

  factory TaskItem.fromRow(Map<String, dynamic> row) {
    final description = row['description'];
    return TaskItem(
      id: _string(row['id'], 'id'),
      organizationId: _string(row['organization_id'], 'organization_id'),
      projectId: _string(row['project_id'], 'project_id'),
      title: _string(row['title'], 'title'),
      description: description is String ? description : '',
      status: TaskStatus.parse(_string(row['status'], 'status')),
      priority: TaskPriority.parse(_string(row['priority'], 'priority')),
      updatedAt: _timestamp(row['updated_at']),
    );
  }

  Map<String, dynamic> toInsertRow() {
    return {
      'organization_id': organizationId,
      'project_id': projectId,
      'title': title,
      'description': description,
      'status': status.wire,
      'priority': priority.wire,
    };
  }

  Map<String, dynamic> toUpdateRow() {
    return {
      'project_id': projectId,
      'title': title,
      'description': description,
      'status': status.wire,
      'priority': priority.wire,
    };
  }

  TaskItem copyWith({
    String? projectId,
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? updatedAt,
  }) {
    return TaskItem(
      id: id,
      organizationId: organizationId,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class TaskDraft {
  const TaskDraft({
    this.id,
    required this.organizationId,
    required this.projectId,
    required this.title,
    this.description = '',
    required this.status,
    required this.priority,
  });

  final String? id;
  final String organizationId;
  final String projectId;
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;

  TaskDraft boundTo(String organizationId) {
    return TaskDraft(
      id: id,
      organizationId: organizationId,
      projectId: projectId,
      title: title,
      description: description,
      status: status,
      priority: priority,
    );
  }
}

String _string(Object? value, String field) {
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('Missing $field');
}

DateTime _timestamp(Object? value) {
  if (value is String) return DateTime.parse(value).toUtc();
  throw const FormatException('Missing timestamp');
}
