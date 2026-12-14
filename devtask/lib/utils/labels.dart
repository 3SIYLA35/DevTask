import 'package:devtask/Models/project.dart';
import 'package:devtask/Models/task.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

extension TaskStatusX on TaskStatus {
  String get label => switch (this) {
        TaskStatus.todo => 'À faire',
        TaskStatus.inProgress => 'En cours',
        TaskStatus.done => 'Terminé',
      };

  Color get color => switch (this) {
        TaskStatus.todo => AppColors.textMuted,
        TaskStatus.inProgress => AppColors.warningAmber,
        TaskStatus.done => AppColors.successGreen,
      };

  TaskStatus get next => switch (this) {
        TaskStatus.todo => TaskStatus.inProgress,
        TaskStatus.inProgress => TaskStatus.done,
        TaskStatus.done => TaskStatus.todo,
      };
}

extension TaskPriorityX on TaskPriority {
  String get label => switch (this) {
        TaskPriority.low => 'Basse',
        TaskPriority.medium => 'Moyenne',
        TaskPriority.high => 'Haute',
      };

  Color get color => switch (this) {
        TaskPriority.low => AppColors.successGreen,
        TaskPriority.medium => AppColors.warningAmber,
        TaskPriority.high => AppColors.dangerRed,
      };
}

extension ProjectStatusX on ProjectStatus {
  String get label => this == ProjectStatus.active ? 'En cours' : 'Terminé';

  Color get color => this == ProjectStatus.active
      ? AppColors.warningAmber
      : AppColors.successGreen;
}

/// 20/12/2026 (sans dépendre du package intl)
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/${d.year}';

/// "Yassine Benali" -> "YB"
String initials(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .take(2)
    .map((w) => w[0].toUpperCase())
    .join();
