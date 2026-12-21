




import 'package:devtask/Models/project.dart';

Project projectFromJson(Map<String, dynamic> json) => Project(
      id: json['_id'] as String,
      name: json['name'] as String,
      description: (json['description'] as String?) ?? '',
      dueDate: DateTime.parse(json['dueDate'] as String),
      status: ProjectStatus.values.byName(
        (json['status'] as String?) ?? 'active',
      ),
      tag: (json['tag'] as String?) ?? 'Mobile',
    );

Map<String, dynamic> projectToJson(Project p) => {
      'id': p.id,
      'name': p.name,
      'description': p.description,
      'dueDate': p.dueDate.toUtc().toIso8601String(),
      'status': p.status.name,
      'tag': p.tag,
    };