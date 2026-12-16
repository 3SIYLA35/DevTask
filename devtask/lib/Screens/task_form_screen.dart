import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../Models/task.dart';
import '../Models/member.dart';
import '../Providers/devtask_provider.dart';
import '../utils/labels.dart';

// ---------------------------------------------------------------------------
// Style helpers
// ---------------------------------------------------------------------------
List<BoxShadow> _softShadow({bool strong = false}) => [
      BoxShadow(
        color: AppColors.primaryPurple.withValues(alpha: strong ? 0.18 : 0.08),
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
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF7F8F8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primaryPurple,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.dangerRed,
          width: 1.5,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.dangerRed,
          width: 1.5,
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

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
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: values.map((item) {
            final isSelected = item == selectedValue;
            final color = colorOf(item);
            return GestureDetector(
              onTap: () => onSelected(item),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.12)
                      : const Color(0xFFF7F8F8),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? color.withValues(alpha: 0.5)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    leadingOf(item),
                    const SizedBox(width: 6),
                    Text(
                      labelOf(item),
                      style: TextStyle(
                        color: isSelected ? color : AppColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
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
      backgroundColor: const Color(0xFFF7F8F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8F8),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: GestureDetector(
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: _softShadow(),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 18,
                  color: AppColors.darkSurface,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          _isEditing ? 'Modifier la tâche' : 'Nouvelle tâche',
          style: const TextStyle(
            color: AppColors.darkSurface,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8F8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryPurple,
                    side: BorderSide(
                      color: AppColors.primaryPurple.withValues(alpha: 0.5),
                    ),
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Annuler',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: _purpleGradient(),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryPurple.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      _isEditing ? 'Enregistrer' : 'Ajouter la tâche',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(const Color(0xFFF7F8F8), AppColors.primaryPurple, 0.05)!,
              const Color(0xFFF7F8F8),
            ],
          ),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [
              _HeroCard(
                isEditing: _isEditing,
                projectName: projectName,
                status: _isEditing ? _status : null,
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: _softShadow(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionLabel('DÉTAILS'),
                    const SizedBox(height: 12),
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
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: _inputDecoration(
                        label: 'Description (optionnelle)',
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 22),
                    const _SectionLabel('ASSIGNATION'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: validAssigneeId,
                      isExpanded: true,
                      decoration: _inputDecoration(),
                      hint: Text(
                        'Choisir un membre',
                        style: TextStyle(
                          color: AppColors.textMuted.withValues(alpha: 0.7),
                        ),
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
                        setState(() => _selectedAssigneeId = value);
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez sélectionner un membre';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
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
                      const SizedBox(height: 22),
                      _buildSelectorSection<TaskStatus>(
                        sectionLabel: 'STATUT',
                        values: TaskStatus.values,
                        selectedValue: _status,
                        labelOf: (s) => s.label,
                        colorOf: (s) => s.color,
                        leadingOf: (s) => Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: s.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        onSelected: (s) => setState(() => _status = s),
                      ),
                    ],
                    const SizedBox(height: 22),
                    const _SectionLabel('ESTIMATION'),
                    const SizedBox(height: 12),
                    FormField<String>(
                      initialValue: _hoursController.text,
                      validator: (_) {
                        final trimmed = _hoursController.text.trim();
                        if (trimmed.isEmpty) return null;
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
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7F8F8),
                                borderRadius: BorderRadius.circular(14),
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
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.darkSurface,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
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
                              const SizedBox(height: 6),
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
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hero Card
// ---------------------------------------------------------------------------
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
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A1E2B),
            AppColors.darkSurface,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: _purpleGradient(),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isEditing ? Icons.edit_note : Icons.add_task,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Modifier la tâche' : 'Nouvelle tâche',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  projectName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (currentStatus != null) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: currentStatus.color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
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

// ---------------------------------------------------------------------------
// Section Label
// ---------------------------------------------------------------------------
class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: AppColors.primaryPurple.withValues(alpha: 0.85),
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Member Row
// ---------------------------------------------------------------------------
class _MemberRow extends StatelessWidget {
  final Member member;

  const _MemberRow({required this.member});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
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
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            member.name,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Stepper Button
// ---------------------------------------------------------------------------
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
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onPressed : null,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: enabled ? _softShadow() : null,
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled ? AppColors.darkSurface : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}