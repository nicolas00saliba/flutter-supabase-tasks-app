/// A failure from a [TaskRepository] implementation, safe to show in the UI.
class RepositoryException implements Exception {
  const RepositoryException(this.message, {this.offline = false});

  final String message;
  final bool offline;

  @override
  String toString() => message;
}
