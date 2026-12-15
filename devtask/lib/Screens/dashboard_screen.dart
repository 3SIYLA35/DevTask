import 'package:devtask/Models/task.dart'; // NOUVEAU (pour TaskStatus)
import 'package:devtask/Providers/devtask_provider.dart';
import 'package:devtask/Widgets/empty_state.dart';
import 'package:devtask/Widgets/stat_card.dart';
import 'package:devtask/theme/app_theme.dart';
import 'package:devtask/utils/labels.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// NOUVEAU : StatefulWidget, car l'écran doit retenir les filtres choisis
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // NOUVEAU : null veut dire « Tous »
  TaskStatus? _statusFilter;
  String? _memberFilter;

  // NOUVEAU : un bouton de filtre (violet s'il est sélectionné)
  Widget _filterButton({
    required String label,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor:
        selected ? AppColors.primaryPurple : AppColors.cardWhite,
        foregroundColor: selected ? Colors.white : AppColors.darkSurface,
      ),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();
    final remaining = provider.remainingTasks;

    // NOUVEAU : on garde les tâches qui respectent les deux filtres
    final filtered = remaining.where((task) {
      final okStatus = _statusFilter == null || task.status == _statusFilter;
      final okMember =
          _memberFilter == null || task.assigneeId == _memberFilter;
      return okStatus && okMember;
    }).toList();

    final cards = [
      StatCard(
        label: 'Projets',
        value: provider.totalProjectsCount,
        icon: Icons.folder_outlined,
        backgroundColor: AppColors.darkSurface,
        textColor: Colors.white,
        iconColor: Colors.white,
      ),
      StatCard(
        label: 'Projets actifs',
        value: provider.activeProjectsCount,
        icon: Icons.play_circle_outline,
        backgroundColor: AppColors.cardWhite,
        textColor: AppColors.darkSurface,
        iconColor: AppColors.primaryPurple,
      ),
      StatCard(
        label: 'Tâches terminées',
        value: provider.completedTasksCount,
        icon: Icons.check_circle_outline,
        backgroundColor: AppColors.primaryPurple,
        textColor: Colors.white,
        iconColor: Colors.white,
      ),
      StatCard(
        label: 'Tâches restantes',
        value: remaining.length,
        icon: Icons.pending_actions,
        backgroundColor: AppColors.cardWhite,
        textColor: AppColors.darkSurface,
        iconColor: AppColors.warningAmber,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: SingleChildScrollView( // NOUVEAU : toute la page défile
        padding: AppSpacing.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cards.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 280,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.4,
              ),
              itemBuilder: (context, index) => cards[index],
            ),
            const SizedBox(height: AppSpacing.xl),
            const Text(
              'Tâches restantes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.darkSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // NOUVEAU : filtre par statut
            const Text(
              'Statut',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _filterButton(
                  label: 'Tous',
                  selected: _statusFilter == null,
                  onPressed: () => setState(() => _statusFilter = null),
                ),
                _filterButton(
                  label: TaskStatus.todo.label,
                  selected: _statusFilter == TaskStatus.todo,
                  onPressed: () =>
                      setState(() => _statusFilter = TaskStatus.todo),
                ),
                _filterButton(
                  label: TaskStatus.inProgress.label,
                  selected: _statusFilter == TaskStatus.inProgress,
                  onPressed: () =>
                      setState(() => _statusFilter = TaskStatus.inProgress),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // NOUVEAU : filtre par membre
            const Text(
              'Membre',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _filterButton(
                  label: 'Tous',
                  selected: _memberFilter == null,
                  onPressed: () => setState(() => _memberFilter = null),
                ),
                ...provider.members.map(
                      (m) => _filterButton(
                    label: m.name,
                    selected: _memberFilter == m.id,
                    onPressed: () => setState(() => _memberFilter = m.id),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // NOUVEAU : deux messages vides différents, puis la liste filtrée
            if (remaining.isEmpty)
              const EmptyStateWidget(
                icon: Icons.check_circle_outline,
                title: 'Aucune tâche restante',
                message: 'Toutes les tâches sont terminées.',
              )
            else if (filtered.isEmpty)
              const EmptyStateWidget(
                icon: Icons.search_off,
                title: 'Aucun résultat',
                message: 'Aucune tâche ne correspond à ces filtres.',
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final task = filtered[index];
                  final project = provider.getProjectById(task.projectId);
                  final member = provider.getMemberById(task.assigneeId);

                  return Container(
                    margin: AppSpacing.listItemMargin,
                    padding: AppSpacing.cardPadding,
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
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
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                '${project?.name ?? 'Projet inconnu'} • '
                                    '${member?.name ?? 'Non assigné'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: task.status.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            task.status.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: task.status.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}