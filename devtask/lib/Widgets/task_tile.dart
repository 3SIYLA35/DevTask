import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../Models/member.dart';
import '../Models/task.dart';
import '../Models/project.dart';
import '../utils/labels.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final Member? assignee;
  final VoidCallback onTap;
  final VoidCallback onStatusTap;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    this.assignee,
    required this.onTap,
    required this.onStatusTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hasDescription = task.description.trim().isNotEmpty;
    final priorityColor = task.priority.color;

    return Padding(
      padding: AppSpacing.listItemMargin,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkSurface.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: onTap,
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: priorityColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      Icons.flag_outlined,
                      color: priorityColor,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkSurface,
                          ),
                        ),
                        if (hasDescription) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            task.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textMuted),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${task.priority.label} · ${task.estimatedHours}h',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _OutlinedStatusPill(
                        label: task.status.label,
                        color: task.status.color,
                        onTap: onStatusTap,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _AssigneeAvatar(assignee: assignee),
                          const SizedBox(width: AppSpacing.xs),
                          IconButton(
                            onPressed: onDelete,
                            tooltip: 'Supprimer',
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: AppColors.dangerRed,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlinedStatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _OutlinedStatusPill({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: color, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _AssigneeAvatar extends StatelessWidget {
  final Member? assignee;

  const _AssigneeAvatar({this.assignee});

  @override
  Widget build(BuildContext context) {
    final member = assignee;
    if (member == null) {
      return const CircleAvatar(
        radius: AppSpacing.lg,
        backgroundColor: AppColors.lightBackground,
        child: Icon(
          Icons.person,
          color: AppColors.textMuted,
          size: AppSpacing.lg,
        ),
      );
    }

    return CircleAvatar(
      radius: AppSpacing.lg,
      backgroundColor: Color(member.colorValue),
      child: Text(
        initials(member.name),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
