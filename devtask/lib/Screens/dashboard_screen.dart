import 'package:devtask/Models/task.dart';
import 'package:devtask/Providers/devtask_provider.dart';
import 'package:devtask/Widgets/empty_state.dart';
import 'package:devtask/theme/app_theme.dart';
import 'package:devtask/utils/labels.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ---------------------------------------------------------------------------
// Ombres réutilisables
// ---------------------------------------------------------------------------
List<BoxShadow> _softShadow({bool strong = false}) => [
      BoxShadow(
        color: AppColors.darkSurface.withValues(alpha: strong ? 0.16 : 0.07),
        blurRadius: strong ? 28 : 18,
        offset: Offset(0, strong ? 12 : 6),
      ),
    ];

Color _priorityColor(TaskPriority priority) => switch (priority) {
      TaskPriority.high => AppColors.dangerRed,
      TaskPriority.medium => AppColors.warningAmber,
      TaskPriority.low => AppColors.textMuted,
    };

// ---------------------------------------------------------------------------
// Écran
// ---------------------------------------------------------------------------
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // null veut dire « Tous »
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
        backgroundColor: AppColors.darkSurface,
        textColor: Colors.white,
        iconColor: Colors.white,
      ),
      _StatTile(
        label: 'Projets actifs',
        value: provider.activeProjectsCount,
        icon: Icons.play_circle_outline,
        backgroundColor: AppColors.cardWhite,
        textColor: AppColors.darkSurface,
        iconColor: AppColors.primaryPurple,
      ),
      _StatTile(
        label: 'Tâches terminées',
        value: provider.completedTasksCount,
        icon: Icons.check_circle_outline,
        backgroundColor: AppColors.primaryPurple,
        textColor: Colors.white,
        iconColor: Colors.white,
      ),
      _StatTile(
        label: 'Tâches restantes',
        value: remaining.length,
        icon: Icons.pending_actions,
        backgroundColor: AppColors.cardWhite,
        textColor: AppColors.darkSurface,
        iconColor: AppColors.warningAmber,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.lightBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Tableau de bord',
          style: TextStyle(
            color: AppColors.darkSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GlobalProgressCard(
              done: provider.completedTasksCount,
              total: provider.completedTasksCount + remaining.length,
            ),
            const SizedBox(height: AppSpacing.md),

            GridView.builder(
              shrinkWrap: true,
              clipBehavior: Clip.none, // pour que les ombres ne soient pas coupées
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tiles.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 280,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                mainAxisExtent: 160,
              ),
              itemBuilder: (context, index) => tiles[index],
            ),
            const SizedBox(height: AppSpacing.xl),

            // ----- En-tête de section + compteur -----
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryPurple.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    '${filtered.length}',
                    style: const TextStyle(
                      color: AppColors.primaryPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // ----- Carte des filtres -----
            Container(
              width: double.infinity,
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: _softShadow(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _FilterLabel('Statut'),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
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
                            () => _statusFilter = TaskStatus.inProgress),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _FilterLabel('Membre'),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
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
            const SizedBox(height: AppSpacing.lg),

            // ----- Liste -----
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

                  return _HoverLift(
                    color: AppColors.cardWhite,
                    margin: AppSpacing.listItemMargin,
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // barre de priorité
                          Container(
                            width: 5,
                            color: _priorityColor(task.priority),
                          ),
                          Expanded(
                            child: Padding(
                              padding: AppSpacing.cardPadding,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          task.title,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.darkSurface,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        _InfoLine(
                                          icon: Icons.folder_outlined,
                                          text: project?.name ??
                                              'Projet inconnu',
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        _InfoLine(
                                          icon: Icons.person_outline,
                                          text: member?.name ?? 'Non assigné',
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  _StatusBadge(status: task.status),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Conteneur avec ombre + effet de survol / appui
// ---------------------------------------------------------------------------
class _HoverLift extends StatefulWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const _HoverLift({
    required this.child,
    required this.color,
    this.padding,
    this.margin,
  });

  @override
  State<_HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<_HoverLift> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            margin: widget.margin,
            padding: widget.padding,
            clipBehavior: Clip.antiAlias,
            transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: _softShadow(strong: _hovered),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Carte de statistique
// ---------------------------------------------------------------------------
class _StatTile extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color backgroundColor;
  final Color textColor;
  final Color iconColor;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.backgroundColor,
    required this.textColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return _HoverLift(
      color: backgroundColor,
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: value.toDouble()),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => Text(
                  '${v.round()}',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: textColor.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Carte sombre d'avancement global
// ---------------------------------------------------------------------------
class _GlobalProgressCard extends StatelessWidget {
  final int done;
  final int total;

  const _GlobalProgressCard({required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    // 0 tâche -> 0 % (on évite la division par zéro)
    final ratio = total == 0 ? 0.0 : done / total;

    return Container(
      width: double.infinity,
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkSurface.withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 12),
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
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primaryPurple.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(
                      Icons.insights_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${(value * 100).round()} %',
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  backgroundColor: AppColors.charcoalAccent,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primaryPurple,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '$done terminée(s) sur $total tâche(s)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.7),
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
// Chip de filtre (avec survol)
// ---------------------------------------------------------------------------
class _FilterChipButton extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_FilterChipButton> createState() => _FilterChipButtonState();
}

class _FilterChipButtonState extends State<_FilterChipButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryPurple
              : _hovered
                  ? AppColors.primaryPurple.withValues(alpha: 0.08)
                  : AppColors.lightBackground,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected
                ? AppColors.primaryPurple
                : _hovered
                    ? AppColors.primaryPurple.withValues(alpha: 0.5)
                    : AppColors.textMuted.withValues(alpha: 0.25),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primaryPurple.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm + 2,
              ),
              child: Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.darkSurface,
                ),
              ),
            ),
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
      style: const TextStyle(
        fontSize: 11,
        letterSpacing: 0.8,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Petits composants de la carte tâche
// ---------------------------------------------------------------------------
class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: AppSpacing.xs + 2),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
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
          const SizedBox(width: AppSpacing.xs + 2),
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