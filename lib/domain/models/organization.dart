class Organization {
  const Organization({
    required this.id,
    required this.name,
    required this.summary,
    required this.detail,
    required this.projectCount,
    required this.taskCount,
  });

  final String id;
  final String name;
  final String summary;
  final String detail;
  final int projectCount;
  final int taskCount;

  Organization copyWith({int? projectCount, int? taskCount}) {
    return Organization(
      id: id,
      name: name,
      summary: summary,
      detail: detail,
      projectCount: projectCount ?? this.projectCount,
      taskCount: taskCount ?? this.taskCount,
    );
  }
}
