import 'package:devtask/Data/mock_data.dart';
import 'package:devtask/Models/project.dart';
import 'package:devtask/Models/task.dart';
import 'package:devtask/Providers/dashboard_provider.dart';
import 'package:devtask/Screens/project_detail_screen.dart';
import 'package:devtask/Screens/project_form_screen.dart';
import 'package:devtask/Screens/task_form_screen.dart';
import 'package:devtask/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'Providers/devtask_provider.dart';
import 'Screens/dashboard_screen.dart';
import 'Screens/project_list_screen.dart';
import 'theme/app_theme.dart';



class AppRoutes {
  static const String home = '/';
  static const String dashboard = '/dashboard';
  static const String projects = '/projects';
  static const String projectForm = '/projects/form';
  static const String projectDetail = '/projects/detail';
  static const String taskForm = '/tasks/form';
} 
void main() {
  runApp(DevTaskApp());
}

class DevTaskApp extends StatelessWidget {
  const DevTaskApp({super.key});

  @override
 Widget build(BuildContext context) {
    return ChangeNotifierProvider<DevTaskProvider>(
      create: (_) => DevTaskProvider(),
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
                builder: (context) => ProjectDetailScreen(projectId: projectId),
              );

            case AppRoutes.taskForm:
              final args = settings.arguments as Map<String, dynamic>?;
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

  static const _pages = <Widget>[
    DashboardScreen(),
    ProjectListScreen(),
    Center(child: Text('Tâches restantes')),
    Center(child: Text('Membres')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _index, children: _pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: AppColors.cardWhite,
        indicatorColor: AppColors.primaryPurple.withValues(alpha: 0.12),
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            label: 'Projets',
          ),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Tâches'),
          NavigationDestination(
            icon: Icon(Icons.group_outlined),
            label: 'Membres',
          ),
        ],
      ),
    );
  }
}
