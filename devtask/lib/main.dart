
import 'package:devtask/Models/project.dart';
import 'package:devtask/Models/task.dart';
import 'package:devtask/Screens/project_detail_screen.dart';
import 'package:devtask/Screens/project_form_screen.dart';
import 'package:devtask/Screens/task_form_screen.dart';
import 'package:devtask/Services/api_service.dart';
import 'package:devtask/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'Providers/devtask_provider.dart';
import 'Screens/dashboard_screen.dart';
import 'Screens/project_list_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String dashboard = '/dashboard';
  static const String projects = '/projects';
  static const String projectForm = '/projects/form';
  static const String projectDetail = '/projects/detail';
  static const String taskForm = '/tasks/form';
}

void main() {
  runApp(const DevTaskApp());
}

class DevTaskApp extends StatelessWidget {
  const DevTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DevTaskProvider>(
      create: (_) => DevTaskProvider(
        api: ApiService(baseUrl: 'https://dev-task-ebon.vercel.app'),
      )..loadAll(),
      child: MaterialApp(
        title: 'DevTask',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: AppRoutes.home,
        routes: {
          AppRoutes.home: (context) => const HomeShell(),
          AppRoutes.dashboard: (context) => const DashboardScreen(),
          AppRoutes.projects: (context) => const ProjectListScreen(),
        },
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case AppRoutes.projectForm:
              final project = settings.arguments as Project?;

              return MaterialPageRoute(
                builder: (context) => ProjectFormScreen(
                  project: project,
                  onSave: (savedProject) {
                    final provider = context.read<DevTaskProvider>();

                    if (project == null) {
                      provider.addProject(savedProject);
                    } else {
                      provider.updateProject(savedProject);
                    }
                  },
                ),
              );

            case AppRoutes.projectDetail:
              final projectId = settings.arguments as String;

              return MaterialPageRoute(
                builder: (context) =>
                    ProjectDetailScreen(projectId: projectId),
              );

            case AppRoutes.taskForm:
              final args =
                  settings.arguments as Map<String, dynamic>?;

              return MaterialPageRoute(
                builder: (context) => TaskFormScreen(
                  projectId: args?['projectId'] as String? ?? '',
                  task: args?['task'] as Task?,
                ),
              );

            default:
              return null;
          }
        },
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  ProjectFilter _projectFilter = ProjectFilter.all;

  void _openProjects(ProjectFilter filter) {
    setState(() {
      _projectFilter = filter;
      _index = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            DashboardScreen(
              onOpenProjects: _openProjects,
            ),
            ProjectListScreen(
              key: ValueKey(_projectFilter),
              initialFilter: _projectFilter,
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: AppColors.cardWhite,
        indicatorColor:
            AppColors.primaryPurple.withValues(alpha: 0.12),
        onDestinationSelected: (i) {
          setState(() {
            _index = i;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            label: 'Projets',
          ),
        ],
      ),
    );
  }
}
