import 'dart:convert';
import 'package:devtask/Models/member.dart';
import 'package:devtask/Models/project.dart';
import 'package:devtask/Models/task.dart';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl;
  final http.Client _client;

  ApiService({
    required this.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<List<Project>> fetchProjects({ProjectStatus? status}) async {
    final query = status != null ? '?status=${status.name}' : '';
    final res = await _client.get(Uri.parse('$baseUrl/api/projects$query'));
    _ensureOk(res);
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => _projectFromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Project> createProject(Project project) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/api/projects'),
      headers: _headers,
      body: jsonEncode(_projectToJson(project, includeId: false)),
    );
    _ensureCreatedOrOk(res);
    return _projectFromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<Project> updateProject(Project project) async {
    final res = await _client.put(
      Uri.parse('$baseUrl/api/projects/${project.id}'),
      headers: _headers,
      body: jsonEncode(_projectToJson(project, includeId: true)),
    );
    _ensureOk(res);
    return _projectFromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> deleteProjectCascade(String projectId) async {
    final res = await _client.delete(Uri.parse('$baseUrl/api/projects/$projectId'));
    _ensureOk(res);
  }

  Future<List<Task>> fetchTasks({String? projectId}) async {
    final query = projectId != null ? '?projectId=$projectId' : '';
    final res = await _client.get(Uri.parse('$baseUrl/api/tasks$query'));
    _ensureOk(res);
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => _taskFromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Task> createTask(Task task) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/api/tasks'),
      headers: _headers,
      body: jsonEncode(_taskToJson(task, includeId: false)),
    );
    _ensureCreatedOrOk(res);
    return _taskFromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<Task> updateTask(Task task) async {
    final res = await _client.put(
      Uri.parse('$baseUrl/api/tasks/${task.id}'),
      headers: _headers,
      body: jsonEncode(_taskToJson(task, includeId: true)),
    );
    _ensureOk(res);
    return _taskFromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<Task> cycleTaskStatus(String taskId) async {
    final res = await _client.patch(Uri.parse('$baseUrl/api/tasks/$taskId/cycle-status'));
    _ensureOk(res);
    return _taskFromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> deleteTask(String taskId) async {
    final res = await _client.delete(Uri.parse('$baseUrl/api/tasks/$taskId'));
    _ensureOk(res);
  }

  Future<List<Member>> fetchMembers() async {
    final res = await _client.get(Uri.parse('$baseUrl/api/members'));
    _ensureOk(res);
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => _memberFromJson(e as Map<String, dynamic>)).toList();
  }

  void _ensureOk(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('API error ${res.statusCode}: ${res.body}');
    }
  }

  void _ensureCreatedOrOk(http.Response res) {
    if (res.statusCode != 201 && (res.statusCode < 200 || res.statusCode >= 300)) {
      throw Exception('API error ${res.statusCode}: ${res.body}');
    }
  }

  String _extractId(Map<String, dynamic> json) {
    final raw = json['_id'] ?? json['id'];
    if (raw == null) {
      throw const FormatException('Missing _id/id in JSON response');
    }
    return raw.toString();
  }

  Project _projectFromJson(Map<String, dynamic> json) => Project(
        id: _extractId(json),
        name: json['name'] as String,
        description: (json['description'] as String?) ?? '',
        dueDate: DateTime.parse(json['dueDate'] as String),
        status: ProjectStatus.values.byName((json['status'] as String?) ?? 'active'),
        tag: (json['tag'] as String?) ?? 'Mobile',
      );

  Map<String, dynamic> _projectToJson(Project p, {required bool includeId}) => {
        if (includeId && p.id.isNotEmpty) 'id': p.id,
        'name': p.name,
        'description': p.description,
        'dueDate': p.dueDate.toUtc().toIso8601String(),
        'status': p.status.name,
        'tag': p.tag,
      };

  Task _taskFromJson(Map<String, dynamic> json) => Task(
        id: _extractId(json),
        projectId: (json['projectId'] ?? '').toString(),
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        assigneeId: (json['assigneeId'] ?? '').toString(),
        priority: TaskPriority.values.byName((json['priority'] as String?) ?? 'medium'),
        status: TaskStatus.values.byName((json['status'] as String?) ?? 'todo'),
        estimatedHours: (json['estimatedHours'] as int?) ?? 2,
      );

  Map<String, dynamic> _taskToJson(Task t, {required bool includeId}) => {
        if (includeId && t.id.isNotEmpty) 'id': t.id,
        'projectId': t.projectId,
        'title': t.title,
        'description': t.description,
        'assigneeId': t.assigneeId,
        'priority': t.priority.name,
        'status': t.status.name,
        'estimatedHours': t.estimatedHours,
      };

  Member _memberFromJson(Map<String, dynamic> json) => Member(
        id: _extractId(json),
        name: json['name'] as String,
        role: (json['role'] as String?) ?? 'Développeur',
        colorValue: (json['colorValue'] as int?) ?? 0xFF6E5BE4,
      );
}