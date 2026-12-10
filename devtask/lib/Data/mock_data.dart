import 'package:devtask/Models/member.dart';
import 'package:devtask/Models/project.dart';
import 'package:devtask/Models/task.dart';


class MockData {
  static final List<Member> members = [
    const Member(
      id: 'm1',
      name: 'Yassine Benali',
      role: 'Chef de projet',
      colorValue: 0xFF6E5BE4,
    ),
    const Member(
      id: 'm2',
      name: 'Salma El Idrissi',
      role: 'Développeuse Flutter',
      colorValue: 0xFF161A23,
    ),
    const Member(
      id: 'm3',
      name: 'Mehdi Mansouri',
      role: 'Développeur Flutter',
      colorValue: 0xFF242937,
    ),
    const Member(
      id: 'm4',
      name: 'Imane Tazi',
      role: 'QA & UI/UX',
      colorValue: 0xFF6E5BE4,
    ),
  ];

  static final List<Project> projects = [
    Project(
      id: 'p1',
      name: 'App Mobile DevTask',
      description: 'Suivi agile des sprints, priorités et tâches de l\'équipe.',
      dueDate: DateTime(2026, 12, 20),
      status: ProjectStatus.active,
      tag: 'Flutter',
    ),
    Project(
      id: 'p2',
      name: 'Portail Client Web',
      description: 'Interface de consultation de l\'avancement et des livrables.',
      dueDate: DateTime(2027, 1, 15),
      status: ProjectStatus.active,
      tag: 'Produit',
    ),
    Project(
      id: 'p3',
      name: 'Audit Sécurité v1',
      description: 'Vérification des règles d\'accès et de validation des données.',
      dueDate: DateTime(2026, 11, 30),
      status: ProjectStatus.completed,
      tag: 'Qualité',
    ),
  ];

  static final List<Task> tasks = [
    const Task(
      id: 't1',
      projectId: 'p1',
      title: 'Créer l\'écran liste des projets',
      description: 'Afficher les cartes projet avec recherche et filtre.',
      assigneeId: 'm1',
      priority: TaskPriority.high,
      status: TaskStatus.done,
      estimatedHours: 4,
    ),
    const Task(
      id: 't2',
      projectId: 'p1',
      title: 'Valider le formulaire de projet',
      description: 'Bloquer les titres vides et choisir la date limite.',
      assigneeId: 'm2',
      priority: TaskPriority.high,
      status: TaskStatus.inProgress,
      estimatedHours: 3,
    ),
    const Task(
      id: 't3',
      projectId: 'p1',
      title: 'Calculer la progression du projet',
      description: 'Pourcentage basé sur les tâches terminées (0% si vide).',
      assigneeId: 'm3',
      priority: TaskPriority.medium,
      status: TaskStatus.todo,
      estimatedHours: 3,
    ),
    const Task(
      id: 't4',
      projectId: 'p2',
      title: 'Préparer le tableau de bord',
      description: 'Compteurs globaux et filtre des tâches restantes.',
      assigneeId: 'm4',
      priority: TaskPriority.medium,
      status: TaskStatus.inProgress,
      estimatedHours: 5,
    ),
  ];
}
