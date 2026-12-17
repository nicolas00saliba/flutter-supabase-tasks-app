import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../domain/models/task_item.dart';
import '../task_board_controller.dart';
import 'task_card.dart';

Color statusColor(TaskStatus status) {
  return switch (status) {
    TaskStatus.todo => AppColors.blue,
    TaskStatus.inProgress => AppColors.accent,
    TaskStatus.done => AppColors.faint,
  };
}

class KanbanBoard extends StatelessWidget {
  const KanbanBoard({
    super.key,
    required this.controller,
    required this.statuses,
    required this.compact,
    required this.onEdit,
    required this.onToggleDone,
  });

  final TaskBoardController controller;
  final List<TaskStatus> statuses;
  final bool compact;
  final void Function(TaskItem task) onEdit;
  final void Function(TaskItem task) onToggleDone;

  @override
  Widget build(BuildContext context) {
    if (compact || statuses.length == 1) {
      return ListView(
        padding: const EdgeInsets.only(bottom: 12),
        children: [
          for (final status in statuses) ...[
            _ColumnHeader(status: status, count: controller.countFor(status)),
            const SizedBox(height: 10),
            ..._cards(status),
            const SizedBox(height: 18),
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < statuses.length; index++) ...[
          if (index > 0) const SizedBox(width: 16),
          Expanded(
            child: _Column(status: statuses[index], board: this),
          ),
        ],
      ],
    );
  }

  List<Widget> _cards(TaskStatus status) {
    final tasks = controller.tasksFor(status);
    if (tasks.isEmpty) {
      return const [_EmptyLane()];
    }
    return [
      for (final task in tasks) ...[
        TaskCard(
          key: Key('task-card-${task.id}'),
          task: task,
          projectName: controller.projectName(task.projectId),
          onEdit: () => onEdit(task),
          onToggleDone: () => onToggleDone(task),
        ),
        const SizedBox(height: 10),
      ],
    ];
  }
}

class _Column extends StatelessWidget {
  const _Column({required this.status, required this.board});

  final TaskStatus status;
  final KanbanBoard board;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: Key('column-${status.wire}'),
      decoration: BoxDecoration(
        color: AppColors.column,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: Column(
          children: [
            _ColumnHeader(
              status: status,
              count: board.controller.countFor(status),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 8),
                children: board._cards(status),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader({required this.status, required this.count});

  final TaskStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: statusColor(status),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(status.label, style: AppText.title.copyWith(fontSize: 18)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.control,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count',
            style: AppText.label.copyWith(fontSize: 12, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}

class _EmptyLane extends StatelessWidget {
  const _EmptyLane();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 18),
      child: Text('Nothing in this lane.', style: AppText.body),
    );
  }
}
