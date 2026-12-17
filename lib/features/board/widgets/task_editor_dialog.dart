import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../domain/models/project.dart';
import '../../../domain/models/task_item.dart';
import 'select_pill.dart';

Future<TaskDraft?> showTaskEditor({
  required BuildContext context,
  required List<Project> projects,
  required String organizationId,
  TaskItem? existing,
}) {
  return showDialog<TaskDraft>(
    context: context,
    barrierColor: const Color(0xC0090B10),
    builder: (context) {
      return _TaskEditorDialog(
        projects: projects,
        organizationId: organizationId,
        existing: existing,
      );
    },
  );
}

class _TaskEditorDialog extends StatefulWidget {
  const _TaskEditorDialog({
    required this.projects,
    required this.organizationId,
    required this.existing,
  });

  final List<Project> projects;
  final String organizationId;
  final TaskItem? existing;

  @override
  State<_TaskEditorDialog> createState() => _TaskEditorDialogState();
}

class _TaskEditorDialogState extends State<_TaskEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(
    text: widget.existing?.title ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.existing?.description ?? '',
  );
  late String _projectId =
      widget.existing?.projectId ??
      (widget.projects.isEmpty ? '' : widget.projects.first.id);
  late TaskStatus _status = widget.existing?.status ?? TaskStatus.todo;
  late TaskPriority _priority =
      widget.existing?.priority ?? TaskPriority.medium;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_projectId.isEmpty) return;
    Navigator.of(context).pop(
      TaskDraft(
        id: widget.existing?.id,
        organizationId: widget.organizationId,
        projectId: _projectId,
        title: _title.text.trim(),
        description: _description.text.trim(),
        status: _status,
        priority: _priority,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final dialogWidth = width >= 720 ? 560.0 : width - 32;
    final editing = widget.existing != null;
    return Dialog(
      backgroundColor: AppColors.column,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppColors.line),
      ),
      child: SizedBox(
        width: dialogWidth,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    editing ? 'Edit task' : 'New task',
                    style: AppText.title.copyWith(fontSize: 26),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Titles stay inside the workspace that is open now.',
                    style: AppText.body,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('task-title-field'),
                    controller: _title,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    style: AppText.label,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'A title is required.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('task-description-field'),
                    controller: _description,
                    minLines: 2,
                    maxLines: 4,
                    style: AppText.body.copyWith(color: AppColors.text),
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                  const SizedBox(height: 16),
                  const Text('PROJECT', style: AppText.kicker),
                  const SizedBox(height: 8),
                  if (widget.projects.isEmpty)
                    const Text(
                      'This workspace has no projects yet.',
                      style: AppText.body,
                    )
                  else
                    DropdownButtonFormField<String>(
                      key: const Key('task-project-field'),
                      initialValue: _projectId,
                      dropdownColor: AppColors.card,
                      style: AppText.label,
                      items: [
                        for (final project in widget.projects)
                          DropdownMenuItem(
                            value: project.id,
                            child: Text(project.name),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _projectId = value);
                      },
                    ),
                  const SizedBox(height: 16),
                  const Text('PRIORITY', style: AppText.kicker),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final priority in TaskPriority.values)
                        SelectPill(
                          label: priority.label,
                          selected: _priority == priority,
                          onTap: () => setState(() => _priority = priority),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('STATUS', style: AppText.kicker),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final status in TaskStatus.values)
                        SelectPill(
                          label: status.label,
                          selected: _status == status,
                          onTap: () => setState(() => _status = status),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        key: const Key('save-task-button'),
                        onPressed: widget.projects.isEmpty ? null : _submit,
                        child: Text(editing ? 'Save' : 'Create task'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
