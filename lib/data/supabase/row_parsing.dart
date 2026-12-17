import '../../domain/models/organization.dart';

/// Reads a PostgREST embedded count (`projects(count)`), which may arrive as
/// a one-element list or a bare map depending on the client decoder.
int embeddedCount(Object? value) {
  if (value is List && value.isNotEmpty) {
    return embeddedCount(value.first);
  }
  if (value is Map && value['count'] is num) {
    return (value['count'] as num).toInt();
  }
  return 0;
}

Organization organizationFromRow(Map<String, dynamic> row) {
  final id = row['id'];
  final name = row['name'];
  if (id is! String || name is! String) {
    throw const FormatException('Organization row is missing id or name');
  }
  final summary = row['summary'];
  final detail = row['detail'];
  return Organization(
    id: id,
    name: name,
    summary: summary is String ? summary : '',
    detail: detail is String ? detail : '',
    projectCount: embeddedCount(row['projects']),
    taskCount: embeddedCount(row['tasks']),
  );
}
