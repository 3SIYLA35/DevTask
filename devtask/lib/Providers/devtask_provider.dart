import 'package:devtask/Models/member.dart';
import 'package:devtask/Models/project.dart';
import 'package:devtask/Models/task.dart';
import 'package:flutter/foundation.dart';

import '../Data/mock_data.dart';

enum ProjectFilter { all, active, completed }

class DevTaskProvider extends ChangeNotifier {
  // Copies : on ne modifie jamais les listes de MockData
  final List<Project> _projects = List.of(MockData.projects);
  final List<Task> _tasks = List.of(MockData.tasks);
  final List<Member> _members = List.of(MockData.members);

  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get tasks => List.unmodifiable(_tasks);
  List<Member> get members => List.unmodifiable(_members);

  int get totalProjectsCount => _projects.length;
  int get activeProjectsCount =>
      _projects.where((p) => p.status == ProjectStatus.active).length;
  int get completedTasksCount =>
      _tasks.where((t) => t.status == TaskStatus.done).length;
  List<Task> get remainingTasks =>
      _tasks.where((t) => t.status != TaskStatus.done).toList();

  Project? getProjectById(String id) {
    for (final p in _projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  Member? getMemberById(String memberId) {
    for (final m in _members) {
      if (m.id == memberId) return m;
    }
    return null;
  }

  List<Task> tasksForProject(String projectId) =>
      _tasks.where((t) => t.projectId == projectId).toList();

  /// 0.0 à 1.0 ; 0.0 si le projet n'a aucune tâche
  double projectProgress(String projectId) {
    final list = tasksForProject(projectId);
    if (list.isEmpty) return 0.0;
    final done = list.where((t) => t.status == TaskStatus.done).length;
    return done / list.length;
  }

  /// Membres distincts assignés aux tâches d'un projet
  List<Member> membersForProject(String projectId) {
    final ids = tasksForProject(projectId).map((t) => t.assigneeId).toSet();
    return _members.where((m) => ids.contains(m.id)).toList();
  }

  /// Recherche par nom + filtre par état
  List<Project> filteredProjects({
    String query = '',
    ProjectFilter filter = ProjectFilter.all,
  }) {
    final q = query.trim().toLowerCase();
    return _projects.where((p) {
      final matchName = q.isEmpty || p.name.toLowerCase().contains(q);
      final matchStatus = switch (filter) {
        ProjectFilter.all => true,
        ProjectFilter.active => p.status == ProjectStatus.active,
        ProjectFilter.completed => p.status == ProjectStatus.completed,
      };
      return matchName && matchStatus;
    }).toList();
  }

  static String newId(String prefix) =>
      '$prefix${DateTime.now().microsecondsSinceEpoch}';

  void addProject(Project project) {
    if (project.name.trim().isEmpty) return;
    _projects.add(project);
    notifyListeners();
  }

  void updateProject(Project project) {
    final i = _projects.indexWhere((p) => p.id == project.id);
    if (i == -1 || project.name.trim().isEmpty) return;
    _projects[i] = project;
    notifyListeners();
  }

  void deleteProjectCascade(String projectId) {
    _projects.removeWhere((p) => p.id == projectId);
    _tasks.removeWhere((t) => t.projectId == projectId);
    notifyListeners();
  }

  void addTask(Task task) {
    if (task.title.trim().isEmpty) return;
    if (getProjectById(task.projectId) == null) return;
    _tasks.add(task);
    notifyListeners();
  }

  void updateTask(Task task) {
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i == -1 || task.title.trim().isEmpty) return;
    _tasks[i] = task;
    notifyListeners();
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
  }

  /// todo -> inProgress -> done -> todo
  void cycleTaskStatus(String taskId) {
    final i = _tasks.indexWhere((t) => t.id == taskId);
    if (i == -1) return;
    final next = switch (_tasks[i].status) {
      TaskStatus.todo => TaskStatus.inProgress,
      TaskStatus.inProgress => TaskStatus.done,
      TaskStatus.done => TaskStatus.todo,
    };
    _tasks[i] = _tasks[i].copyWith(status: next);
    notifyListeners();
  }
}
