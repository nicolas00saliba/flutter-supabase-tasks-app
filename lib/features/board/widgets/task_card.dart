import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../domain/models/task_item.dart';
import 'priority_chip.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.projectName,
    required this.onEdit,
    required this.onToggleDone,
  });

  final TaskItem task;
  final String projectName;
  final VoidCallback onEdit;
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) {
    final done = task.status == TaskStatus.done;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PriorityChip(priority: task.priority),
                      const Spacer(),
                      Text(
                        projectName,
                        style: AppText.label.copyWith(
                          color: AppColors.faint,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    task.title,
                    style: AppText.label.copyWith(
                      fontSize: 16,
                      height: 1.25,
                      decoration: done ? TextDecoration.lineThrough : null,
                      decorationColor: AppColors.faint,
                    ),
                  ),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      task.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(fontSize: 13, height: 1.35),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        formatShortDate(task.updatedAt),
                        style: AppText.label.copyWith(
                          color: AppColors.faint,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        key: Key('edit-${task.id}'),
                        tooltip: 'Edit ${task.title}',
                        onPressed: onEdit,
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: AppColors.muted,
                        ),
                      ),
                      IconButton(
                        key: Key('complete-${task.id}'),
                        tooltip: done
                            ? 'Reopen ${task.title}'
                            : 'Mark ${task.title} done',
                        onPressed: onToggleDone,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          done ? Icons.replay_rounded : Icons.check_rounded,
                          size: 18,
                          color: done ? AppColors.faint : AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: ColoredBox(
                color: priorityColor(task.priority),
                child: const SizedBox(width: 4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
