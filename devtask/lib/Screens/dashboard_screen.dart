import 'package:devtask/Models/task.dart';
import 'package:devtask/Providers/devtask_provider.dart';
import 'package:devtask/Widgets/empty_state.dart';
import 'package:devtask/theme/app_theme.dart';
import 'package:devtask/utils/labels.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ---------------------------------------------------------------------------
// Style
// ---------------------------------------------------------------------------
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

// ---------------------------------------------------------------------------
// Écran
// ---------------------------------------------------------------------------
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  TaskStatus? _statusFilter;
  String? _memberFilter;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();
    final remaining = provider.remainingTasks;

    final filtered = remaining.where((task) {
      final okStatus = _statusFilter == null || task.status == _statusFilter;
      final okMember =
          _memberFilter == null || task.assigneeId == _memberFilter;
      return okStatus && okMember;
    }).toList();

    final tiles = [
      _StatTile(
        label: 'Projets',
        value: provider.totalProjectsCount,
        icon: Icons.folder_outlined,
      ),
      _StatTile(
        label: 'Projets actifs',
        value: provider.activeProjectsCount,
        icon: Icons.play_circle_outline,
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
      backgroundColor: const Color(0xFFF7F8F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8F8),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Tableau de bord',
          style: TextStyle(
            color: AppColors.darkSurface,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(const Color(0xFFF7F8F8), AppColors.primaryPurple, 0.06)!,
              const Color(0xFFF7F8F8),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GlobalProgressCard(
                done: provider.completedTasksCount,
                total: provider.completedTasksCount + remaining.length,
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                clipBehavior: Clip.none,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tiles.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 280,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 110, // reduced height
                ),
                itemBuilder: (context, index) => tiles[index],
              ),
              const SizedBox(height: 28),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tâches restantes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkSurface,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
                      '${filtered.length}',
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

              // Filters
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: _softShadow(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FilterLabel('Statut'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChipButton(
                          label: 'Tous',
                          selected: _statusFilter == null,
                          onTap: () => setState(() => _statusFilter = null),
                        ),
                        _FilterChipButton(
                          label: TaskStatus.todo.label,
                          selected: _statusFilter == TaskStatus.todo,
                          onTap: () => setState(() => _statusFilter = TaskStatus.todo),
                        ),
                        _FilterChipButton(
                          label: TaskStatus.inProgress.label,
                          selected: _statusFilter == TaskStatus.inProgress,
                          onTap: () => setState(() => _statusFilter = TaskStatus.inProgress),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const _FilterLabel('Membre'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChipButton(
                          label: 'Tous',
                          selected: _memberFilter == null,
                          onTap: () => setState(() => _memberFilter = null),
                        ),
                        ...provider.members.map(
                          (m) => _FilterChipButton(
                            label: m.name,
                            selected: _memberFilter == m.id,
                            onTap: () => setState(() => _memberFilter = m.id),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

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

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        boxShadow: _softShadow(),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  _InfoLine(
                                    icon: Icons.folder_outlined,
                                    text: project?.name ?? 'Projet inconnu',
                                  ),
                                  const SizedBox(height: 4),
                                  _InfoLine(
                                    icon: Icons.person_outline,
                                    text: member?.name ?? 'Non assigné',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            _StatusBadge(status: task.status),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stat Tile (compact - icon + number same line)
// ---------------------------------------------------------------------------
class _StatTile extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: _purpleGradient(),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryPurple.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: value.toDouble()),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => Text(
                  '${v.round()}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMuted.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Global Progress Card
// ---------------------------------------------------------------------------
class _GlobalProgressCard extends StatelessWidget {
  final int done;
  final int total;

  const _GlobalProgressCard({required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : done / total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A1E2B),
            AppColors.darkSurface,
          ],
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
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: _purpleGradient(),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(Icons.insights_outlined, color: Colors.white, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${(value * 100).round()} %',
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Container(
                      height: 7,
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                    FractionallySizedBox(
                      widthFactor: value.clamp(0.0, 1.0),
                      child: Container(
                        height: 7,
                        decoration: BoxDecoration(gradient: _purpleGradient()),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '$done terminée(s) sur $total tâche(s)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.55),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Filter Chip
// ---------------------------------------------------------------------------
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? _purpleGradient() : null,
          color: selected ? null : AppColors.primaryPurple.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primaryPurple.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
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
        fontSize: 11,
        letterSpacing: 0.8,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryPurple.withValues(alpha: 0.85),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small components
// ---------------------------------------------------------------------------
class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.primaryPurple.withValues(alpha: 0.8)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted.withValues(alpha: 0.9),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: status.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}