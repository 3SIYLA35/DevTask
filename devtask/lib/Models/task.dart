enum TaskPriority { low, medium, high }

enum TaskStatus { todo, inProgress, done }

class Task {
  final String id;
  final String projectId;
  final String title;
  final String description;
  final String assigneeId;
  final TaskPriority priority;
  final TaskStatus status;
  final int estimatedHours;

  const Task({
    required this.id,
    required this.projectId,
    required this.title,
    this.description = '',
    required this.assigneeId,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.todo,
    this.estimatedHours = 2,
  });

  Task copyWith({
    String? id,
    String? projectId,
    String? title,
    String? description,
    String? assigneeId,
    TaskPriority? priority,
    TaskStatus? status,
    int? estimatedHours,
  }) {
    return Task(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      assigneeId: assigneeId ?? this.assigneeId,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      estimatedHours: estimatedHours ?? this.estimatedHours,
    );
  }
}