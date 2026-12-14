import 'package:devtask/Models/member.dart';
import 'package:devtask/Models/project.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/labels.dart';

/// Carte d'un projet. Ne lit pas le Provider : tout arrive en paramètres.
class ProjectCard extends StatelessWidget {
  final Project project;
  final double progress; // 0.0 à 1.0
  final int doneCount;
  final int totalCount;
  final List<Member> members;
  final VoidCallback onTap;
  final VoidCallback? onEdit;

  const ProjectCard({
    super.key,
    required this.project,
    required this.progress,
    required this.doneCount,
    required this.totalCount,
    required this.members,
    required this.onTap,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(fontSize: 12, color: AppColors.textMuted);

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
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          _Badge(project.tag, AppColors.primaryPurple),
                          _Badge(project.status.label, project.status.color),
                        ],
                      ),
                    ),
                    if (onEdit != null)
                      IconButton(
                        onPressed: onEdit,
                        tooltip: 'Modifier le projet',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  project.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkSurface,
                  ),
                ),
                if (project.description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    project.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(formatDate(project.dueDate), style: muted),
                    const Spacer(),
                    Text(
                      '${(progress * 100).round()} %',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    color: AppColors.primaryPurple,
                    backgroundColor: AppColors.lightBackground,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$doneCount terminé / $totalCount total',
                        style: muted,
                      ),
                    ),
                    for (final m in members.take(3))
                      Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.xs),
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: Color(m.colorValue),
                          child: Text(
                            initials(m.name),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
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

class _Badge extends StatelessWidget {
  final String text;
  final Color color;

  const _Badge(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

/// Utilisé par ProjectFormScreen (Membre 2). À garder tant qu'il l'importe d'ici.
class SectionCard extends StatelessWidget {
  final Widget child;

  const SectionCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColors.textMuted.withValues(alpha: 0.12),
        ),
      ),
      child: child,
    );
  }
}
