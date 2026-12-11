import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../providers/devtask_provider.dart';
import '../utils/labels.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_bar.dart';
import '../widgets/task_tile.dart';
import '../widgets/delete_project_dialog.dart';
import 'project_form_screen.dart';
import 'task_form_screen.dart';

class ProjectDetailScreen extends StatelessWidget {
  final String projectId;

  const ProjectDetailScreen({
    super.key,
    required this.projectId,
  });

  void _openTaskForm(BuildContext context, String id, {Task? task}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TaskFormScreen(projectId: id, task: task),
      ),
    );
  }

  Future<void> _confirmDeleteProject(
    BuildContext context,
    Project project,
  ) async {
    final confirmed = await showDeleteProjectDialog(context, project);
    if (confirmed && context.mounted) {
      context.read<DevTaskProvider>().deleteProjectCascade(project.id);
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmDeleteTask(BuildContext context, Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer la tâche'),
          content: Text('Voulez-vous vraiment supprimer « ${task.title} » ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.dangerRed,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      context.read<DevTaskProvider>().deleteTask(task.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tâche supprimée')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();
    final project = provider.getProjectById(projectId);

    if (project == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: AppSpacing.screenPadding,
          child: EmptyStateWidget(
            icon: Icons.folder_off_outlined,
            title: 'Projet introuvable',
            message: 'Ce projet n\'existe pas ou a été supprimé.',
            actionLabel: 'Retour',
            onAction: () => Navigator.of(context).maybePop(),
          ),
        ),
      );
    }

    final tasks = provider.tasksForProject(projectId);
    final progress = provider.projectProgress(projectId);
    final doneCount = tasks.where((t) => t.status == TaskStatus.done).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(project.name),
        actions: [
          IconButton(
            tooltip: 'Modifier le projet',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProjectFormScreen(project: project),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Supprimer le projet',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDeleteProject(context, project),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryPurple,
        foregroundColor: Colors.white,
        tooltip: 'Ajouter une tâche',
        onPressed: () => _openTaskForm(context, project.id),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          _ProjectHeaderCard(project: project),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: AppColors.cardWhite,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: ProgressBar(
              progress: progress,
              doneCount: doneCount,
              totalCount: tasks.length,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Tâches (${tasks.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkSurface,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (tasks.isEmpty)
            EmptyStateWidget(
              icon: Icons.checklist,
              title: 'Aucune tâche',
              message:
                  'Ajoutez une première tâche pour suivre l\'avancement de ce projet.',
              actionLabel: 'Ajouter une tâche',
              onAction: () => _openTaskForm(context, project.id),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final assignee = provider.getMemberById(task.assigneeId);
                return TaskTile(
                  task: task,
                  assignee: assignee,
                  onTap: () => _openTaskForm(context, project.id, task: task),
                  onStatusTap: () =>
                      context.read<DevTaskProvider>().cycleTaskStatus(task.id),
                  onDelete: () => _confirmDeleteTask(context, task),
                );
              },
            ),
          const SizedBox(height: AppSpacing.xl * 3),
        ],
      ),
    );
  }
}

class _ProjectHeaderCard extends StatelessWidget {
  final Project project;

  const _ProjectHeaderCard({required this.project});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryPurple.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              project.tag,
              style: const TextStyle(
                color: AppColors.primaryPurple,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            project.name,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkSurface,
                ),
          ),
          if (project.description.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              project.description,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: AppSpacing.lg,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                formatDate(project.dueDate),
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
