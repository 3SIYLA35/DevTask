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

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  static const _filters = {
    ProjectFilter.all: 'Tous',
    ProjectFilter.active: 'En cours',
    ProjectFilter.completed: 'Terminés',
  };

  final _searchController = TextEditingController();
  String _query = '';
  ProjectFilter _filter = ProjectFilter.all;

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

  /// Création si [project] est null, sinon modification.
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
        builder: (_) => ProjectDetailScreen(projectId: projectId),
      ),
    );
  }

  OutlineInputBorder _searchBorder([Color? color]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: color == null ? BorderSide.none : BorderSide(color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DevTaskProvider>();
    final projects = provider.filteredProjects(query: _query, filter: _filter);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Projets'),
        backgroundColor: AppColors.lightBackground,
        scrolledUnderElevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_projects',
        tooltip: 'Nouveau projet',
        backgroundColor: AppColors.primaryPurple,
        foregroundColor: Colors.white,
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Rechercher un projet…',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                prefixIcon: const Icon(Icons.search),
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
                fillColor: AppColors.cardWhite,
                border: _searchBorder(),
                enabledBorder: _searchBorder(),
                focusedBorder: _searchBorder(AppColors.primaryPurple),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final entry in _filters.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: _filter == entry.key,
                    showCheckmark: false,
                    selectedColor: AppColors.primaryPurple,
                    backgroundColor: AppColors.cardWhite,
                    labelStyle: TextStyle(
                      color: _filter == entry.key
                          ? Colors.white
                          : AppColors.darkSurface,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    onSelected: (_) => setState(() => _filter = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(child: _buildList(provider, projects)),
          ],
        ),
      ),
    );
  }

  Widget _buildList(DevTaskProvider provider, List<Project> projects) {
    // Aucun projet du tout
    if (provider.projects.isEmpty) {
      return SingleChildScrollView(
        child: EmptyStateWidget(
          icon: Icons.create_new_folder_outlined,
          title: 'Aucun projet',
          message: 'Créez votre premier projet pour commencer.',
          actionLabel: 'Créer un projet',
          onAction: _openForm,
        ),
      );
    }

    // La recherche ou le filtre ne donne rien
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

    return ListView.builder(
      // Marge basse pour que le bouton + ne cache pas la dernière carte
      padding: const EdgeInsets.only(bottom: AppSpacing.xl * 4),
      itemCount: projects.length,
      itemBuilder: (context, i) {
        final project = projects[i];
        final tasks = provider.tasksForProject(project.id);
        return ProjectCard(
          key: ValueKey(project.id),
          project: project,
          progress: provider.projectProgress(project.id),
          doneCount:
              tasks.where((t) => t.status == TaskStatus.done).length,
          totalCount: tasks.length,
          members: provider.membersForProject(project.id),
          onTap: () => _openDetail(project.id),
          onEdit: () => _openForm(project),
        );
      },
    );
  }
}
