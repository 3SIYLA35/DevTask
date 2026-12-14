import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/devtask_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/project_list_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => DevTaskProvider(),
      child: const DevTaskApp(),
    ),
  );
}

class DevTaskApp extends StatelessWidget {
  const DevTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevTask',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const HomeShell(),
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
