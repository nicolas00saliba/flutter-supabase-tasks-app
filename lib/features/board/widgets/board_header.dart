import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../domain/models/organization.dart';

class BoardHeader extends StatelessWidget {
  const BoardHeader({
    super.key,
    required this.compact,
    required this.demoMode,
    required this.organization,
    required this.offline,
    required this.canSimulateOffline,
    required this.onSwitchOrganization,
    required this.onCreate,
    required this.onToggleOffline,
    this.onSignOut,
  });

  final bool compact;
  final bool demoMode;
  final Organization? organization;
  final bool offline;
  final bool canSimulateOffline;
  final VoidCallback onSwitchOrganization;
  final VoidCallback onCreate;
  final VoidCallback onToggleOffline;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final brand = _BrandLockup(demoMode: demoMode);
    final workspace = _WorkspaceButton(
      organization: organization,
      onPressed: onSwitchOrganization,
      expand: compact,
    );
    final connection = canSimulateOffline
        ? _ConnectionPill(offline: offline, onPressed: onToggleOffline)
        : const SizedBox.shrink();
    final create = FilledButton.icon(
      key: const Key('new-task-button'),
      onPressed: onCreate,
      icon: const Icon(Icons.add, size: 18),
      label: const Text('New task'),
    );
    final signOut = onSignOut == null
        ? null
        : TextButton(onPressed: onSignOut, child: const Text('Sign out'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (compact) ...[
          Row(
            children: [
              Expanded(child: brand),
              ?signOut,
            ],
          ),
          const SizedBox(height: 12),
          workspace,
          const SizedBox(height: 10),
          Row(children: [connection, const Spacer(), create]),
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              brand,
              const Spacer(),
              workspace,
              if (canSimulateOffline) ...[
                const SizedBox(width: 10),
                connection,
              ],
              ?signOut,
              const SizedBox(width: 10),
              create,
            ],
          ),
        const SizedBox(height: 10),
        const Text(
          'Demonstration project. Sample data, not client work.',
          style: AppText.body,
        ),
      ],
    );
  }
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup({required this.demoMode});

  final bool demoMode;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'T',
            style: AppText.display.copyWith(
              color: AppColors.accentInk,
              fontSize: 22,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TASKBOARD', style: AppText.display),
            const SizedBox(height: 4),
            Text(
              demoMode ? 'SAMPLE DATA' : 'SUPABASE',
              style: AppText.kicker.copyWith(color: AppColors.accent),
            ),
          ],
        ),
      ],
    );
  }
}

class _WorkspaceButton extends StatelessWidget {
  const _WorkspaceButton({
    required this.organization,
    required this.onPressed,
    required this.expand,
  });

  final Organization? organization;
  final VoidCallback onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final name = organization?.name ?? 'Choose a workspace';
    final summary = organization?.summary ?? 'No workspace yet';
    return Material(
      color: AppColors.control,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: const Key('org-switcher-button'),
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: [
              _Monogram(name: name, color: AppColors.accent),
              const SizedBox(width: 10),
              Flexible(
                fit: expand ? FlexFit.tight : FlexFit.loose,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WORKSPACE',
                      style: AppText.kicker.copyWith(fontSize: 10),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.label.copyWith(fontSize: 15),
                    ),
                    Text(
                      summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(fontSize: 12, height: 1.2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.expand_more, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectionPill extends StatelessWidget {
  const _ConnectionPill({required this.offline, required this.onPressed});

  final bool offline;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = offline ? AppColors.rose : AppColors.accent;
    return Material(
      color: AppColors.column,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        key: const Key('offline-toggle'),
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: 0.7)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                offline ? 'Offline' : 'Online',
                style: AppText.label.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MonogramBadge extends StatelessWidget {
  const MonogramBadge({super.key, required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _Monogram(name: name, color: color);
  }
}

class _Monogram extends StatelessWidget {
  const _Monogram({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        monogramFor(name),
        style: AppText.label.copyWith(
          color: AppColors.accentInk,
          fontFamily: 'Syne',
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }
}
