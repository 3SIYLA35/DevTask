import 'package:devtask/Models/task.dart';
import 'package:devtask/Providers/devtask_provider.dart';
import 'package:devtask/Widgets/empty_state.dart';
import 'package:devtask/theme/app_theme.dart';
import 'package:devtask/utils/labels.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'project_list_screen.dart';
import 'task_form_screen.dart';

const Color _backgroundColor = Color(0xFFF7F7FB);
const Color _darkColor = Color(0xFF1A1E2B);

List<BoxShadow> _softShadow({bool strong = false}) => [
  BoxShadow(
    color: AppColors.primaryPurple.withValues(alpha: strong ? 0.15 : 0.07),
    blurRadius: strong ? 18 : 12,
    offset: Offset(0, strong ? 7 : 4),
  ),
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.025),
    blurRadius: 4,
    offset: const Offset(0, 2),
  ),
];

LinearGradient _purpleGradient() => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color.lerp(AppColors.primaryPurple, Colors.white, 0.22)!,
    AppColors.primaryPurple,
  ],
);

class DashboardScreen extends StatefulWidget {
  final ValueChanged<ProjectFilter>? onOpenProjects;

  const DashboardScreen({super.key, this.onOpenProjects});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  TaskStatus? _statusFilter;
  String? _memberFilter;

  void _openTask(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TaskFormScreen(projectId: task.projectId, task: task),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();
    final error = provider.errorMessage;
    if (error != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(error),
              backgroundColor: AppColors.dangerRed,
            ),
          );
        provider.clearError();
      });
    }
    final remaining = provider.remainingTasks;

    final filtered = remaining.where((task) {
      final matchesStatus =
          _statusFilter == null || task.status == _statusFilter;

      final matchesMember =
          _memberFilter == null || task.assigneeId == _memberFilter;

      return matchesStatus && matchesMember;
    }).toList();

    final tiles = [
      _StatTile(
        label: 'Projets',
        value: provider.totalProjectsCount,
        icon: Icons.folder_outlined,
        onTap: () => widget.onOpenProjects?.call(ProjectFilter.all),
      ),
      _StatTile(
        label: 'Projets actifs',
        value: provider.activeProjectsCount,
        icon: Icons.play_circle_outline,
        onTap: () => widget.onOpenProjects?.call(ProjectFilter.active),
      ),
      _StatTile(
        label: 'Tâches terminées',
        value: provider.completedTasksCount,
        icon: Icons.check_circle_outline,
      ),
      _StatTile(
        label: 'Tâches restantes',
        value: remaining.length,
        icon: Icons.pending_actions,
      ),
    ];

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 54,
        title: const Text(
          'Tableau de bord',
          style: TextStyle(
            color: AppColors.darkSurface,
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(_backgroundColor, AppColors.primaryPurple, 0.045)!,
              _backgroundColor,
            ],
          ),
        ),
        child:provider.isLoading && provider.projects.isEmpty
            ? const Center(child: CircularProgressIndicator())
            :RefreshIndicator(
          onRefresh: provider.loadAll,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _GlobalProgressCard(
                  done: provider.completedTasksCount,
                  total: provider.completedTasksCount + remaining.length,
                ),
          
                const SizedBox(height: 12),
          
                GridView.builder(
                  shrinkWrap: true,
                  clipBehavior: Clip.none,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: tiles.length,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 280,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 88,
                  ),
                  itemBuilder: (context, index) => tiles[index],
                ),
          
                const SizedBox(height: 20),
          
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tâches restantes',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkSurface,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: _purpleGradient(),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        boxShadow: _softShadow(),
                      ),
                      child: Text(
                        '${filtered.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
          
                const SizedBox(height: 10),
          
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: _softShadow(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FilterLabel('Statut'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          _FilterChipButton(
                            label: 'Tous',
                            selected: _statusFilter == null,
                            onTap: () => setState(() => _statusFilter = null),
                          ),
                          _FilterChipButton(
                            label: TaskStatus.todo.label,
                            selected: _statusFilter == TaskStatus.todo,
                            onTap: () =>
                                setState(() => _statusFilter = TaskStatus.todo),
                          ),
                          _FilterChipButton(
                            label: TaskStatus.inProgress.label,
                            selected: _statusFilter == TaskStatus.inProgress,
                            onTap: () => setState(
                              () => _statusFilter = TaskStatus.inProgress,
                            ),
                          ),
                        ],
                      ),
          
                      const SizedBox(height: 13),
          
                      const _FilterLabel('Membre'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          _FilterChipButton(
                            label: 'Tous',
                            selected: _memberFilter == null,
                            onTap: () => setState(() => _memberFilter = null),
                          ),
                          ...provider.members.map(
                            (member) => _FilterChipButton(
                              label: member.name,
                              selected: _memberFilter == member.id,
                              onTap: () =>
                                  setState(() => _memberFilter = member.id),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
          
                const SizedBox(height: 12),
          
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
                    clipBehavior: Clip.none,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final task = filtered[index];
                      final project = provider.getProjectById(task.projectId);
                      final member = provider.getMemberById(task.assigneeId);
          
                      return _TaskCard(
                        task: task,
                        projectName: project?.name ?? 'Projet inconnu',
                        memberName: member?.name ?? 'Non assigné',
                        onTap: () => _openTask(task),
                      );
                    },
                  ),
          
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final VoidCallback? onTap;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: _softShadow(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: _purpleGradient(),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: _softShadow(),
                    ),
                    child: Icon(icon, color: Colors.white, size: 17),
                  ),
                  const SizedBox(width: 9),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: value.toDouble()),
                    duration: const Duration(milliseconds: 550),
                    curve: Curves.easeOutCubic,
                    builder: (context, animatedValue, _) => Text(
                      '${animatedValue.round()}',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkSurface,
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted.withValues(alpha: 0.95),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlobalProgressCard extends StatelessWidget {
  final int done;
  final int total;

  const _GlobalProgressCard({required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : done / total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF222437), _darkColor],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: ratio),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Avancement global',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  Container(
                    width: 31,
                    height: 31,
                    decoration: BoxDecoration(
                      gradient: _purpleGradient(),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.insights_outlined,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${(value * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '$done / $total tâches',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.58),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Container(
                      height: 6,
                      color: Colors.white.withValues(alpha: 0.13),
                    ),
                    FractionallySizedBox(
                      widthFactor: value.clamp(0.0, 1.0),
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(gradient: _purpleGradient()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          gradient: selected ? _purpleGradient() : null,
          color: selected
              ? null
              : AppColors.primaryPurple.withValues(alpha: 0.065),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: selected ? _softShadow() : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.darkSurface,
          ),
        ),
      ),
    );
  }
}

class _FilterLabel extends StatelessWidget {
  final String text;

  const _FilterLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 10,
        letterSpacing: 0.8,
        fontWeight: FontWeight.w800,
        color: AppColors.primaryPurple.withValues(alpha: 0.9),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final Task task;
  final String projectName;
  final String memberName;
  final VoidCallback onTap;

  const _TaskCard({
    required this.task,
    required this.projectName,
    required this.memberName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: _softShadow(),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 43,
                  decoration: BoxDecoration(
                    gradient: _purpleGradient(),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _InfoLine(icon: Icons.folder_outlined, text: projectName),
                      const SizedBox(height: 3),
                      _InfoLine(icon: Icons.person_outline, text: memberName),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [_StatusBadge(status: task.status)],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 12,
          color: AppColors.primaryPurple.withValues(alpha: 0.8),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              color: AppColors.textMuted.withValues(alpha: 0.95),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final TaskStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: status.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}
