import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../Models/project.dart';
import '../Models/task.dart';
import '../Providers/devtask_provider.dart';
import '../utils/labels.dart';
import '../Widgets/delete_project_dialog.dart';
import '../Widgets/empty_state.dart';
import '../Widgets/progress_bar.dart';
import '../Widgets/task_tile.dart';
import 'project_form_screen.dart';
import 'task_form_screen.dart';

List<BoxShadow> _softShadow({bool strong = false}) => [
  BoxShadow(
    color: AppColors.primaryPurple.withValues(alpha: strong ? 0.18 : 0.08),
    blurRadius: strong ? 24 : 16,
    offset: Offset(0, strong ? 10 : 6),
  ),
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.03),
    blurRadius: 4,
    offset: const Offset(0, 2),
  ),
];

LinearGradient _purpleGradient() => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color.lerp(AppColors.primaryPurple, Colors.white, 0.25)!,
    AppColors.primaryPurple,
  ],
);

class ProjectDetailScreen extends StatelessWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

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
    if (!confirmed || !context.mounted) return;

    final provider = context.read<DevTaskProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    provider.deleteProjectCascade(project.id);

    final err = provider.errorMessage;
    if (err != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppColors.dangerRed),
      );
      provider.clearError();
      return;
    }

    navigator.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Projet supprimé')));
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
            style: TextButton.styleFrom(foregroundColor: AppColors.dangerRed),
            child: const Text('Supprimer'),
          ),
        ],
      );
    },
  );

  if (confirmed == true && context.mounted) {
    final provider = context.read<DevTaskProvider>();
    provider.deleteTask(task.id);

    final err = provider.errorMessage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? 'Tâche supprimée'),
        backgroundColor: err != null ? AppColors.dangerRed : null,
      ),
    );
    if (err != null) provider.clearError();
  }
}

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();
    final project = provider.getProjectById(projectId);

    if (project == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F8F8),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF7F8F8),
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          leading: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Center(
              child: _CircleIconButton(
                icon: Icons.arrow_back_ios_new,
                color: AppColors.darkSurface,
                tooltip: 'Retour',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
        ),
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
      backgroundColor: const Color(0xFFF7F8F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8F8),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: _CircleIconButton(
              icon: Icons.arrow_back_ios_new,
              color: AppColors.darkSurface,
              tooltip: 'Retour',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        title: Text(
          project.name,
          style: const TextStyle(
            color: AppColors.darkSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          Center(
            child: _CircleIconButton(
              icon: Icons.edit_outlined,
              color: AppColors.darkSurface,
              tooltip: 'Modifier le projet',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProjectFormScreen(
                      project: project,
                      onSave: context.read<DevTaskProvider>().updateProject,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          Center(
            child: _CircleIconButton(
              icon: Icons.delete_outline,
              color: AppColors.dangerRed,
              tooltip: 'Supprimer le projet',
              onPressed: () => _confirmDeleteProject(context, project),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: _purpleGradient(),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryPurple.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          highlightElevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          onPressed: () => _openTaskForm(context, project.id),
          icon: const Icon(Icons.add, size: 22),
          label: const Text(
            'Tâche',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(
                const Color(0xFFF7F8F8),
                AppColors.primaryPurple,
                0.05,
              )!,
              const Color(0xFFF7F8F8),
            ],
          ),
        ),
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            _ProjectHeaderCard(
              project: project,
              progress: progress,
              doneCount: doneCount,
              totalCount: tasks.length,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tâches',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkSurface,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: _purpleGradient(),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryPurple.withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    '${tasks.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (tasks.isEmpty)
              const EmptyStateWidget(
                icon: Icons.checklist,
                title: 'Aucune tâche',
                message: 'Ajoutez une première tâche pour suivre l\'avancement de ce projet.',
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
                    onStatusTap: () {
                      final provider = context.read<DevTaskProvider>();
                      provider.cycleTaskStatus(task.id);
                      if (provider.errorMessage != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(provider.errorMessage!),
                            backgroundColor: AppColors.dangerRed,
                          ),
                        );
                        provider.clearError();
                      }
                    },
                    onDelete: () => _confirmDeleteTask(context, task),
                  );
                },
              ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Circle Icon Button
// ---------------------------------------------------------------------------
class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  const _CircleIconButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        elevation: 0,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: _softShadow(),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Project Header Card
// ---------------------------------------------------------------------------
class _ProjectHeaderCard extends StatelessWidget {
  final Project project;
  final double progress;
  final int doneCount;
  final int totalCount;

  const _ProjectHeaderCard({
    required this.project,
    required this.progress,
    required this.doneCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final secondaryOnDark = Colors.white.withValues(alpha: 0.65);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF1A1E2B), AppColors.darkSurface],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              gradient: _purpleGradient(),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              project.tag,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            project.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (project.description.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              project.description,
              style: TextStyle(
                color: secondaryOnDark,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: secondaryOnDark,
              ),
              const SizedBox(width: 6),
              Text(
                formatDate(project.dueDate),
                style: TextStyle(color: secondaryOnDark, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(14),
            ),
            child: ProgressBar(
              progress: progress,
              doneCount: doneCount,
              totalCount: totalCount,
              onDark: true,
            ),
          ),
        ],
      ),
    );
  }
}
