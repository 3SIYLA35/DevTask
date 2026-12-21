import 'package:devtask/Models/member.dart';
import 'package:devtask/Models/project.dart';
import 'package:devtask/Models/task.dart';
import 'package:flutter/foundation.dart';

import '../Services/api_service.dart';

enum ProjectFilter { all, active, completed }

class DevTaskProvider extends ChangeNotifier {
  final ApiService _api;

  List<Project> _projects = [];
  List<Task> _tasks = [];
  List<Member> _members = [];

  bool isLoading = false;
  bool isSyncing = false;
  String? errorMessage;

  DevTaskProvider({required ApiService api}) : _api = api;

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

  double projectProgress(String projectId) {
    final list = tasksForProject(projectId);
    if (list.isEmpty) return 0.0;
    final done = list.where((t) => t.status == TaskStatus.done).length;
    return done / list.length;
  }

  List<Member> membersForProject(String projectId) {
    final ids = tasksForProject(projectId).map((t) => t.assigneeId).toSet();
    return _members.where((m) => ids.contains(m.id)).toList();
  }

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

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  Future<void> loadAll() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _api.fetchProjects(),
        _api.fetchTasks(),
        _api.fetchMembers(),
      ]);
      _projects = results[0] as List<Project>;
      _tasks = results[1] as List<Task>;
      _members = results[2] as List<Member>;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void addProject(Project project) {
    if (project.name.trim().isEmpty) return;
    _projects.add(project);
    notifyListeners();
    _syncCreateProject(project);
  }

  void updateProject(Project project) {
    final i = _projects.indexWhere((p) => p.id == project.id);
    if (i == -1 || project.name.trim().isEmpty) return;
    final previous = _projects[i];
    _projects[i] = project;
    notifyListeners();
    _syncUpdateProject(project, previous);
  }

  void deleteProjectCascade(String projectId) {
    final removedProjects = _projects.where((p) => p.id == projectId).toList();
    final removedTasks = _tasks.where((t) => t.projectId == projectId).toList();
    if (removedProjects.isEmpty) return;

    _projects.removeWhere((p) => p.id == projectId);
    _tasks.removeWhere((t) => t.projectId == projectId);
    notifyListeners();
    _syncDeleteProjectCascade(projectId, removedProjects, removedTasks);
  }

  void addTask(Task task) {
    if (task.title.trim().isEmpty) return;
    if (getProjectById(task.projectId) == null) return;
    _tasks.add(task);
    notifyListeners();
    _syncCreateTask(task);
  }

  void updateTask(Task task) {
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i == -1 || task.title.trim().isEmpty) return;
    final previous = _tasks[i];
    _tasks[i] = task;
    notifyListeners();
    _syncUpdateTask(task, previous);
  }

  void deleteTask(String taskId) {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final removed = _tasks[idx];
    _tasks.removeAt(idx);
    notifyListeners();
    _syncDeleteTask(taskId, removed);
  }

  void cycleTaskStatus(String taskId) {
    final i = _tasks.indexWhere((t) => t.id == taskId);
    if (i == -1) return;
    final previous = _tasks[i];
    final next = switch (previous.status) {
      TaskStatus.todo => TaskStatus.inProgress,
      TaskStatus.inProgress => TaskStatus.done,
      TaskStatus.done => TaskStatus.todo,
    };
    _tasks[i] = previous.copyWith(status: next);
    notifyListeners();
    _syncCycleTaskStatus(taskId, previous);
  }

  Future<void> _runSync(Future<void> Function() action) async {
    isSyncing = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  void _syncCreateProject(Project project) {
    _runSync(() async {
      final created = await _api.createProject(project);
      final idx = _projects.indexWhere((p) => identical(p, project));
      if (idx != -1) {
        _projects[idx] = created;
      } else {
        final byId = _projects.indexWhere((p) => p.id == project.id && project.id.isNotEmpty);
        if (byId != -1) _projects[byId] = created;
      }
    }).then((_) {
      if (errorMessage != null) {
        _projects.removeWhere(
          (p) => identical(p, project) || (project.id.isNotEmpty && p.id == project.id),
        );
        notifyListeners();
      }
    });
  }

  void _syncUpdateProject(Project project, Project previous) {
    _runSync(() async {
      final updated = await _api.updateProject(project);
      final idx = _projects.indexWhere((p) => p.id == project.id);
      if (idx != -1) _projects[idx] = updated;
    }).then((_) {
      if (errorMessage != null) {
        final idx = _projects.indexWhere((p) => p.id == project.id);
        if (idx != -1) _projects[idx] = previous;
        notifyListeners();
      }
    });
  }

  void _syncDeleteProjectCascade(
    String projectId,
    List<Project> removedProjects,
    List<Task> removedTasks,
  ) {
    _runSync(() async {
      await _api.deleteProjectCascade(projectId);
    }).then((_) {
      if (errorMessage != null) {
        _projects.addAll(removedProjects);
        _tasks.addAll(removedTasks);
        notifyListeners();
      }
    });
  }

  void _syncCreateTask(Task task) {
    _runSync(() async {
      final created = await _api.createTask(task);
      final idx = _tasks.indexWhere((t) => identical(t, task));
      if (idx != -1) {
        _tasks[idx] = created;
      } else {
        final byId = _tasks.indexWhere((t) => t.id == task.id && task.id.isNotEmpty);
        if (byId != -1) _tasks[byId] = created;
      }
    }).then((_) {
      if (errorMessage != null) {
        _tasks.removeWhere(
          (t) => identical(t, task) || (task.id.isNotEmpty && t.id == task.id),
        );
        notifyListeners();
      }
    });
  }

  void _syncUpdateTask(Task task, Task previous) {
    _runSync(() async {
      final updated = await _api.updateTask(task);
      final idx = _tasks.indexWhere((t) => t.id == task.id);
      if (idx != -1) _tasks[idx] = updated;
    }).then((_) {
      if (errorMessage != null) {
        final idx = _tasks.indexWhere((t) => t.id == task.id);
        if (idx != -1) _tasks[idx] = previous;
        notifyListeners();
      }
    });
  }

  void _syncDeleteTask(String taskId, Task removed) {
    _runSync(() async {
      await _api.deleteTask(taskId);
    }).then((_) {
      if (errorMessage != null) {
        _tasks.add(removed);
        notifyListeners();
      }
    });
  }

  void _syncCycleTaskStatus(String taskId, Task previous) {
    _runSync(() async {
      final updated = await _api.cycleTaskStatus(taskId);
      final idx = _tasks.indexWhere((t) => t.id == taskId);
      if (idx != -1) _tasks[idx] = updated;
    }).then((_) {
      if (errorMessage != null) {
        final idx = _tasks.indexWhere((t) => t.id == taskId);
        if (idx != -1) _tasks[idx] = previous;
        notifyListeners();
      }
    });
  }
}