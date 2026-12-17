import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../domain/models/task_item.dart';
import '../task_board_controller.dart';

class StatStrip extends StatelessWidget {
  const StatStrip({super.key, required this.controller});

  final TaskBoardController controller;

  @override
  Widget build(BuildContext context) {
    final organization = controller.currentOrganization;
    final tiles = [
      _Stat(
        value: '${controller.countFor(TaskStatus.todo)}',
        label: 'To do',
        color: AppColors.blue,
      ),
      _Stat(
        value: '${controller.countFor(TaskStatus.inProgress)}',
        label: 'In progress',
        color: AppColors.accent,
      ),
      _Stat(
        value: '${controller.countFor(TaskStatus.done)}',
        label: 'Done',
        color: AppColors.faint,
      ),
      _Stat(
        value: '${organization?.projectCount ?? controller.projects.length}',
        label: 'Projects',
        color: AppColors.amber,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 720;
        final columns = compact ? 2 : 4;
        final gap = 12.0;
        final tileWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final tile in tiles)
              SizedBox(
                width: tileWidth,
                child: _StatTile(stat: tile),
              ),
          ],
        );
      },
    );
  }
}

class _Stat {
  const _Stat({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.column,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 28,
              decoration: BoxDecoration(
                color: stat.color,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stat.value,
                    style: AppText.display.copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stat.label.toUpperCase(),
                    style: AppText.kicker.copyWith(
                      fontSize: 10,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
