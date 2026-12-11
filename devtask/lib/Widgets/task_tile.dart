import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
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

    return Padding(
      padding: AppSpacing.listItemMargin,
      child: Material(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _StatusPill(
                      label: task.status.label,
                      color: task.status.color,
                      onTap: onStatusTap,
                    ),
                    IconButton(
                      onPressed: onDelete,
                      tooltip: 'Supprimer',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.dangerRed,
                      ),
                    ),
                  ],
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
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    _StatusPill(
                      label: task.priority.label,
                      color: task.priority.color,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${task.estimatedHours}h',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const Spacer(),
                    _AssigneeAvatar(assignee: assignee),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _StatusPill({
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    if (onTap == null) {
      return pill;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      onTap: onTap,
      child: pill,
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
