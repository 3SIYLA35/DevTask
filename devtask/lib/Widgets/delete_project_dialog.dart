import 'package:flutter/material.dart';
import '../Models/project.dart';

Future<bool> showDeleteProjectDialog(
    BuildContext context,
    Project project,
    ) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Supprimer le projet'),
      content: Text(
        'Voulez-vous vraiment supprimer « ${project.name} » '
            'et toutes ses tâches ?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Supprimer'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}