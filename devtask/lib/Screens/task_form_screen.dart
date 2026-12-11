import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../providers/devtask_provider.dart';
import '../utils/labels.dart';

class TaskFormScreen extends StatefulWidget {
  final String projectId;
  final Task? task;

  const TaskFormScreen({
    super.key,
    required this.projectId,
    this.task,
  });

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _hoursController;

  String? _selectedAssigneeId;
  late TaskPriority _priority;
  late TaskStatus _status;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.task;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _hoursController = TextEditingController(
      text: (existing?.estimatedHours ?? 2).toString(),
    );
    _selectedAssigneeId = existing?.assigneeId;
    _priority = existing?.priority ?? TaskPriority.medium;
    _status = existing?.status ?? TaskStatus.todo;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label, {String? hint}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide.none,
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppColors.cardWhite,
      border: border,
      enabledBorder: border,
      focusedBorder: border,
      errorBorder: border,
      focusedErrorBorder: border,
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<DevTaskProvider>();
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final hoursText = _hoursController.text.trim();
    final estimatedHours = hoursText.isEmpty ? 2 : int.parse(hoursText);

    if (_isEditing) {
      provider.updateTask(
        widget.task!.copyWith(
          title: title,
          description: description,
          assigneeId: _selectedAssigneeId,
          priority: _priority,
          status: _status,
          estimatedHours: estimatedHours,
        ),
      );
    } else {
      provider.addTask(
        Task(
          id: DevTaskProvider.newId('t'),
          projectId: widget.projectId,
          title: title,
          description: description,
          assigneeId: _selectedAssigneeId!,
          priority: _priority,
          estimatedHours: estimatedHours,
        ),
      );
    }

    final messenger = ScaffoldMessenger.of(context);
    final message = _isEditing ? 'Tâche modifiée' : 'Tâche ajoutée';
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildSelectorSection<T>({
    required String title,
    required List<T> values,
    required T selectedValue,
    required String Function(T) labelOf,
    required Color Function(T) colorOf,
    required ValueChanged<T> onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.darkSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: values.map((item) {
            final isSelected = item == selectedValue;
            final color = colorOf(item);
            return ChoiceChip(
              label: Text(labelOf(item)),
              selected: isSelected,
              showCheckmark: false,
              backgroundColor: AppColors.cardWhite,
              selectedColor: color.withValues(alpha: 0.12),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              labelStyle: TextStyle(
                color: isSelected ? color : AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) => onSelected(item),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final members = context.watch<DevTaskProvider>().members;
    final validAssigneeId =
        members.any((m) => m.id == _selectedAssigneeId)
            ? _selectedAssigneeId
            : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier la tâche' : 'Nouvelle tâche'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: _inputDecoration('Titre'),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le titre est obligatoire';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _descriptionController,
              decoration: _inputDecoration('Description (optionnelle)'),
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: validAssigneeId,
              decoration: _inputDecoration('Membre assigné'),
              hint: const Text('Choisir un membre'),
              items: members
                  .map(
                    (member) => DropdownMenuItem<String>(
                      value: member.id,
                      child: Text(member.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedAssigneeId = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez sélectionner un membre';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSelectorSection<TaskPriority>(
              title: 'Priorité',
              values: TaskPriority.values,
              selectedValue: _priority,
              labelOf: (p) => p.label,
              colorOf: (p) => p.color,
              onSelected: (p) => setState(() => _priority = p),
            ),
            if (_isEditing) ...[
              const SizedBox(height: AppSpacing.lg),
              _buildSelectorSection<TaskStatus>(
                title: 'Statut',
                values: TaskStatus.values,
                selectedValue: _status,
                labelOf: (s) => s.label,
                colorOf: (s) => s.color,
                onSelected: (s) => setState(() => _status = s),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _hoursController,
              decoration: _inputDecoration(
                'Heures estimées',
                hint: '2',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return null;
                }
                final parsed = int.tryParse(trimmed);
                if (parsed == null || parsed <= 0) {
                  return 'Entrez un entier positif';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Enregistrer' : 'Ajouter la tâche'),
            ),
          ],
        ),
      ),
    );
  }
}
