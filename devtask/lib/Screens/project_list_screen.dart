
import 'package:devtask/Models/project.dart';
import 'package:devtask/Models/task.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Providers/devtask_provider.dart';
import '../theme/app_theme.dart';
import '../Widgets/empty_state.dart';
import '../Widgets/project_card.dart';
import 'project_detail_screen.dart';
import 'project_form_screen.dart';

List<BoxShadow> _softShadow({bool strong = false}) => [
  BoxShadow(
    color: AppColors.primaryPurple.withValues(
      alpha: strong ? 0.18 : 0.08,
    ),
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

class ProjectListScreen extends StatefulWidget {
  final ProjectFilter initialFilter;

  const ProjectListScreen({
    super.key,
    this.initialFilter = ProjectFilter.all,
  });

  @override
  State<ProjectListScreen> createState() =>
      _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  static const _filters = {
    ProjectFilter.all: 'Tous',
    ProjectFilter.active: 'En cours',
    ProjectFilter.completed: 'Terminés',
  };

  final _searchController = TextEditingController();

  String _query = '';
  late ProjectFilter _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetSearch() {
    _searchController.clear();

    setState(() {
      _query = '';
      _filter = ProjectFilter.all;
    });
  }

  void _openForm([Project? project]) {
    final provider = context.read<DevTaskProvider>();

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ProjectFormScreen(
          project: project,
          onSave: project == null
              ? provider.addProject
              : provider.updateProject,
        ),
      ),
    );
  }

  void _openDetail(String projectId) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            ProjectDetailScreen(projectId: projectId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();

    final projects = provider.filteredProjects(
      query: _query,
      filter: _filter,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F8),
      appBar: AppBar(
        title: const Text(
          'Mes Projets',
          style: TextStyle(
            color: AppColors.darkSurface,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFFF7F8F8),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: _purpleGradient(),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryPurple.withValues(
                alpha: 0.35,
              ),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          heroTag: 'fab_projects',
          tooltip: 'Nouveau projet',
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          highlightElevation: 0,
          onPressed: _openForm,
          child: const Icon(Icons.add, size: 28),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: _softShadow(),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) {
                    setState(() => _query = v);
                  },
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(
                    color: AppColors.darkSurface,
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Rechercher un projet…',
                    hintStyle: TextStyle(
                      color: AppColors.textMuted.withValues(
                        alpha: 0.7,
                      ),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: AppColors.primaryPurple.withValues(
                        alpha: 0.8,
                      ),
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Effacer',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: AppColors.primaryPurple.withValues(
                          alpha: 0.5,
                        ),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final entry in _filters.entries) ...[
                      _FilterChip(
                        label: entry.value,
                        selected: _filter == entry.key,
                        onTap: () {
                          setState(() => _filter = entry.key);
                        },
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: _buildList(provider, projects),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(
  DevTaskProvider provider,
  List<Project> projects,
) {
  if (provider.isLoading && provider.projects.isEmpty) {
    return const Center(child: CircularProgressIndicator());
  }

  if (provider.projects.isEmpty) {
    return RefreshIndicator(
      onRefresh: provider.loadAll,
      child: ListView(
        children: [
          const SizedBox(height: 80),
          EmptyStateWidget(
            icon: Icons.create_new_folder_outlined,
            title: 'Aucun projet',
            message: 'Créez votre premier projet pour commencer.',
            actionLabel: 'Créer un projet',
            onAction: _openForm,
          ),
        ],
      ),
    );
  }

  if (projects.isEmpty) {
    return SingleChildScrollView(
      child: EmptyStateWidget(
        icon: Icons.search_off,
        title: 'Aucun projet trouvé',
        message: 'Modifiez la recherche ou le filtre.',
        actionLabel: 'Réinitialiser',
        onAction: _resetSearch,
      ),
    );
  }

  return RefreshIndicator(
    onRefresh: provider.loadAll,
    child: ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: projects.length,
      itemBuilder: (context, i) {
        final project = projects[i];
        final tasks = provider.tasksForProject(project.id);

        return ProjectCard(
          key: ValueKey(project.id),
          project: project,
          progress: provider.projectProgress(project.id),
          doneCount: tasks.where((t) => t.status == TaskStatus.done).length,
          totalCount: tasks.length,
          members: provider.membersForProject(project.id),
          onTap: () => _openDetail(project.id),
          onEdit: () => _openForm(project),
        );
      },
    ),
  );
}

}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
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
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          gradient: selected ? _purpleGradient() : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primaryPurple.withValues(
                      alpha: 0.28,
                    ),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : _softShadow(),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected
                ? Colors.white
                : AppColors.darkSurface,
          ),
        ),
      ),
    );
  }
}
