import 'package:devtask/Data/mock_data.dart';
import 'package:devtask/Models/project.dart';
import 'package:devtask/Screens/project_form_screen.dart';
import 'package:devtask/theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevTask',
      debugShowCheckedModeBanner: false,
      
      theme: AppTheme.theme,
      // home: ProjectFormScreen(
      //   onSave: (Project savedProject){
      //     debugPrint("projet enregistre :${savedProject.name} ${savedProject.tag}");
      //   },
      // ),
      home: ProjectFormScreen(
        project: MockData.projects.first,
        onSave: (Project updatedproject){
          debugPrint("projet modifier : ${updatedproject.name}");
        },
      ),
    );
  }
}

