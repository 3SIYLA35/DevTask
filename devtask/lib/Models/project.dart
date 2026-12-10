
enum ProjectStatus { active, completed }
class Project {
  final String id;
  final String name;
  final String description;
  final DateTime dueDate;
  final ProjectStatus status;
  final String tag;

  const Project({
    required this.id,
    required this.name,
    required this.description,
    required this.dueDate,
    this.status = ProjectStatus.active,
    this.tag = 'Mobile',
  });

  Project copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? dueDate,
    ProjectStatus? status,
    String? tag,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      tag: tag ?? this.tag,
    );
  }
}