import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../Models/task.dart';
import '../Models/member.dart';
import '../Models/project.dart';
import '../Providers/devtask_provider.dart';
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

  InputDecoration _inputDecoration({
    String? label,
    String? hint,
  }) {
    final noBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide.none,
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(
        color: AppColors.primaryPurple,
        width: 1.5,
      ),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppColors.lightBackground,
      border: noBorder,
      enabledBorder: noBorder,
      errorBorder: noBorder,
      focusedBorder: focusedBorder,
      focusedErrorBorder: focusedBorder,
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

  int _currentHours() {
    return int.tryParse(_hoursController.text.trim()) ?? 2;
  }

  void _stepHours(int delta, FormFieldState<String> field) {
    final next = (_currentHours() + delta).clamp(1, 999);
    setState(() {
      _hoursController.text = next.toString();
    });
    field.didChange(_hoursController.text);
  }

  Widget _buildSelectorSection<T>({
    required String sectionLabel,
    required List<T> values,
    required T selectedValue,
    required String Function(T) labelOf,
    required Color Function(T) colorOf,
    required Widget Function(T) leadingOf,
    required ValueChanged<T> onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(sectionLabel),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: values.map((item) {
            final isSelected = item == selectedValue;
            final color = colorOf(item);
            return ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  leadingOf(item),
                  const SizedBox(width: AppSpacing.xs),
                  Text(labelOf(item)),
                ],
              ),
              selected: isSelected,
              showCheckmark: false,
              backgroundColor: AppColors.lightBackground,
              selectedColor: color.withValues(alpha: 0.12),
              side: isSelected
                  ? BorderSide(color: color, width: 1)
                  : BorderSide.none,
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
    final provider = context.watch<DevTaskProvider>();
    final members = provider.members;
    final projectName = provider.getProjectById(widget.projectId)?.name ?? '';
    final validAssigneeId =
        members.any((m) => m.id == _selectedAssigneeId)
            ? _selectedAssigneeId
            : null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.lightBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.md),
          child: Center(
            child: Tooltip(
              message: 'Retour',
              child: Material(
                color: AppColors.cardWhite,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const Padding(
                    padding: EdgeInsets.all(AppSpacing.sm),
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      size: 18,
                      color: AppColors.darkSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Text(
          _isEditing ? 'Modifier la tâche' : 'Nouvelle tâche',
          style: const TextStyle(
            color: AppColors.darkSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.lg),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkSurface.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryPurple,
                      side: const BorderSide(color: AppColors.primaryPurple),
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _save,
                    child: Text(
                      _isEditing ? 'Enregistrer' : 'Ajouter la tâche',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            _HeroCard(
              isEditing: _isEditing,
              projectName: projectName,
              status: _isEditing ? _status : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkSurface.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionLabel('DÉTAILS'),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: _titleController,
                    decoration: _inputDecoration(label: 'Titre'),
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
                    decoration: _inputDecoration(
                      label: 'Description (optionnelle)',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _SectionLabel('ASSIGNATION'),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    initialValue: validAssigneeId,
                    isExpanded: true,
                    decoration: _inputDecoration(),
                    hint: const Text(
                      'Choisir un membre',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    selectedItemBuilder: (context) => members
                        .map((member) => _MemberRow(member: member))
                        .toList(),
                    items: members
                        .map(
                          (member) => DropdownMenuItem<String>(
                            value: member.id,
                            child: _MemberRow(member: member),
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
                    sectionLabel: 'PRIORITÉ',
                    values: TaskPriority.values,
                    selectedValue: _priority,
                    labelOf: (p) => p.label,
                    colorOf: (p) => p.color,
                    leadingOf: (p) => Icon(
                      Icons.flag_outlined,
                      size: 14,
                      color: p.color,
                    ),
                    onSelected: (p) => setState(() => _priority = p),
                  ),
                  if (_isEditing) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _buildSelectorSection<TaskStatus>(
                      sectionLabel: 'STATUT',
                      values: TaskStatus.values,
                      selectedValue: _status,
                      labelOf: (s) => s.label,
                      colorOf: (s) => s.color,
                      leadingOf: (s) => Container(
                        width: AppSpacing.sm,
                        height: AppSpacing.sm,
                        decoration: BoxDecoration(
                          color: s.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      onSelected: (s) => setState(() => _status = s),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  const _SectionLabel('ESTIMATION'),
                  const SizedBox(height: AppSpacing.sm),
                  FormField<String>(
                    initialValue: _hoursController.text,
                    validator: (_) {
                      final trimmed = _hoursController.text.trim();
                      if (trimmed.isEmpty) {
                        return null;
                      }
                      final parsed = int.tryParse(trimmed);
                      if (parsed == null || parsed <= 0) {
                        return 'Entrez un entier positif';
                      }
                      return null;
                    },
                    builder: (field) {
                      final hours = _currentHours();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lightBackground,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Row(
                              children: [
                                _StepperButton(
                                  icon: Icons.remove,
                                  enabled: hours > 1,
                                  onPressed: () => _stepHours(-1, field),
                                ),
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '$hours',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.darkSurface,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      const Text(
                                        'h',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _StepperButton(
                                  icon: Icons.add,
                                  enabled: true,
                                  onPressed: () => _stepHours(1, field),
                                ),
                              ],
                            ),
                          ),
                          if (field.hasError) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              field.errorText!,
                              style: const TextStyle(
                                color: AppColors.dangerRed,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final bool isEditing;
  final String projectName;
  final TaskStatus? status;

  const _HeroCard({
    required this.isEditing,
    required this.projectName,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    final currentStatus = status;
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryPurple,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              isEditing ? Icons.edit_note : Icons.add_task,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Modifier la tâche' : 'Nouvelle tâche',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  projectName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (currentStatus != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: currentStatus.color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                currentStatus.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  final Member member;

  const _MemberRow({required this.member});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: AppSpacing.md,
          backgroundColor: Color(member.colorValue),
          child: Text(
            initials(member.name),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            member.name,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onPressed;

  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardWhite,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onPressed : null,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            color: enabled ? AppColors.darkSurface : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
