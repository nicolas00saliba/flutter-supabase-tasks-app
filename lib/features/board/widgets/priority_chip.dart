import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../domain/models/task_item.dart';

Color priorityColor(TaskPriority priority) {
  return switch (priority) {
    TaskPriority.high => AppColors.rose,
    TaskPriority.medium => AppColors.amber,
    TaskPriority.low => AppColors.blue,
  };
}

class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final color = priorityColor(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        priority.label.toUpperCase(),
        style: AppText.kicker.copyWith(color: color, letterSpacing: 1.1),
      ),
    );
  }
}
