import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../domain/models/task_item.dart';
import 'task_board_controller.dart';
import 'widgets/board_header.dart';
import 'widgets/kanban_column.dart';
import 'widgets/org_switcher_dialog.dart';
import 'widgets/select_pill.dart';
import 'widgets/stat_strip.dart';
import 'widgets/status_banner.dart';
import 'widgets/task_editor_dialog.dart';

class TaskBoardPage extends StatefulWidget {
  const TaskBoardPage({
    super.key,
    required this.controller,
    required this.demoMode,
    this.onSignOut,
  });

  final TaskBoardController controller;
  final bool demoMode;
  final VoidCallback? onSignOut;

  @override
  State<TaskBoardPage> createState() => _TaskBoardPageState();
}

class _TaskBoardPageState extends State<TaskBoardPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.bootstrap();
  }

  Future<void> _edit(TaskItem? existing) async {
    final controller = widget.controller;
    final organizationId = controller.organizationId;
    if (organizationId == null) return;
    final draft = await showTaskEditor(
      context: context,
      projects: controller.projects,
      organizationId: organizationId,
      existing: existing,
    );
    if (draft == null || !mounted) return;
    await controller.saveTask(draft);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.9, -1.15),
            radius: 1.15,
            colors: [AppColors.glow, AppColors.canvas],
            stops: [0, 0.55],
          ),
        ),
        child: Column(
          children: [
            const ColoredBox(
              color: AppColors.accent,
              child: SizedBox(height: 3, width: double.infinity),
            ),
            Expanded(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) {
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 900;
                          final filter = controller.statusFilter;
                          final statuses = filter == null
                              ? TaskStatus.values
                              : [filter];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              BoardHeader(
                                compact: compact,
                                demoMode: widget.demoMode,
                                organization: controller.currentOrganization,
                                offline: controller.offlineSimulation,
                                canSimulateOffline:
                                    controller.canSimulateOffline,
                                onSwitchOrganization: () {
                                  showOrganizationSwitcher(
                                    context: context,
                                    controller: controller,
                                  );
                                },
                                onCreate: () => _edit(null),
                                onToggleOffline: () {
                                  controller.setOfflineSimulation(
                                    !controller.offlineSimulation,
                                  );
                                },
                                onSignOut: widget.onSignOut,
                              ),
                              const SizedBox(height: 16),
                              StatStrip(controller: controller),
                              const SizedBox(height: 14),
                              SizedBox(
                                height: 44,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    SelectPill(
                                      key: const Key('filter-all'),
                                      label: 'All',
                                      count: controller.tasks.length,
                                      selected: filter == null,
                                      onTap: () =>
                                          controller.setStatusFilter(null),
                                    ),
                                    const SizedBox(width: 8),
                                    for (final status in TaskStatus.values) ...[
                                      SelectPill(
                                        key: Key('filter-${status.wire}'),
                                        label: status.label,
                                        count: controller.countFor(status),
                                        selected: filter == status,
                                        onTap: () =>
                                            controller.setStatusFilter(status),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                  ],
                                ),
                              ),
                              if (controller.banner != null) ...[
                                const SizedBox(height: 12),
                                StatusBanner(
                                  banner: controller.banner!,
                                  onAction: () {
                                    if (controller.offlineSimulation) {
                                      controller.setOfflineSimulation(false);
                                    } else {
                                      controller.retry();
                                    }
                                  },
                                ),
                              ],
                              const SizedBox(height: 14),
                              Expanded(
                                child:
                                    controller.loading &&
                                        controller.tasks.isEmpty
                                    ? const _BoardSkeleton()
                                    : controller.tasks.isEmpty &&
                                          !controller.loading
                                    ? const _EmptyBoard()
                                    : KanbanBoard(
                                        controller: controller,
                                        statuses: statuses,
                                        compact: compact,
                                        onEdit: _edit,
                                        onToggleDone: (task) {
                                          final next =
                                              task.status == TaskStatus.done
                                              ? TaskStatus.todo
                                              : TaskStatus.done;
                                          controller.setStatus(task.id, next);
                                        },
                                      ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyBoard extends StatelessWidget {
  const _EmptyBoard();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('No tasks in this workspace yet.', style: AppText.body),
    );
  }
}

class _BoardSkeleton extends StatelessWidget {
  const _BoardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < 3; index++) ...[
          if (index > 0) const SizedBox(width: 16),
          const Expanded(child: _SkeletonColumn()),
        ],
      ],
    );
  }
}

class _SkeletonColumn extends StatelessWidget {
  const _SkeletonColumn();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.column,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            for (var index = 0; index < 2; index++) ...[
              if (index > 0) const SizedBox(height: 10),
              Container(
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.control,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
