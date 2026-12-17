import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../task_board_controller.dart';
import 'board_header.dart';

Future<void> showOrganizationSwitcher({
  required BuildContext context,
  required TaskBoardController controller,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0xC0090B10),
    builder: (context) {
      return ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return _OrganizationDialog(controller: controller);
        },
      );
    },
  );
}

class _OrganizationDialog extends StatelessWidget {
  const _OrganizationDialog({required this.controller});

  final TaskBoardController controller;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final dialogWidth = width >= 640 ? 520.0 : width - 32;
    const accents = [AppColors.accent, AppColors.amber, AppColors.blue];
    return Dialog(
      key: const Key('org-sheet'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: AppColors.column,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppColors.line),
      ),
      child: SizedBox(
        width: dialogWidth,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('Switch workspace', style: AppText.title),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Tasks and projects stay inside the workspace you select.',
                style: AppText.body,
              ),
              const SizedBox(height: 16),
              for (
                var index = 0;
                index < controller.organizations.length;
                index++
              ) ...[
                if (index > 0) const SizedBox(height: 10),
                _OrganizationTile(
                  name: controller.organizations[index].name,
                  summary: controller.organizations[index].summary,
                  detail: controller.organizations[index].detail,
                  projectCount: controller.organizations[index].projectCount,
                  taskCount: controller.organizations[index].taskCount,
                  selected:
                      controller.organizations[index].id ==
                      controller.organizationId,
                  accent: accents[index % accents.length],
                  onTap: () {
                    final id = controller.organizations[index].id;
                    Navigator.of(context).pop();
                    controller.selectOrganization(id);
                  },
                  tileKey: Key(
                    'org-option-${controller.organizations[index].id}',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'Demonstration project. Sample workspaces, not client work.',
                style: AppText.kicker,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrganizationTile extends StatelessWidget {
  const _OrganizationTile({
    required this.name,
    required this.summary,
    required this.detail,
    required this.projectCount,
    required this.taskCount,
    required this.selected,
    required this.accent,
    required this.onTap,
    required this.tileKey,
  });

  final String name;
  final String summary;
  final String detail;
  final int projectCount;
  final int taskCount;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;
  final Key tileKey;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.control : AppColors.canvas,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: tileKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? accent : AppColors.line,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              MonogramBadge(name: name, color: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppText.label.copyWith(fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(
                      summary,
                      style: AppText.body.copyWith(fontSize: 13, height: 1.2),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(
                        fontSize: 12,
                        height: 1.2,
                        color: AppColors.faint,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$projectCount projects · $taskCount tasks',
                      style: AppText.label.copyWith(
                        color: AppColors.faint,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                color: selected ? accent : AppColors.faint,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
