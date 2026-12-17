import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../board_banner.dart';

class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key, required this.banner, required this.onAction});

  final BoardBanner banner;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final offline = banner.kind == BoardBannerKind.offline;
    final accent = offline ? AppColors.amber : AppColors.rose;
    final background = offline
        ? AppColors.bannerOffline
        : AppColors.bannerError;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(
              offline ? Icons.cloud_off_outlined : Icons.error_outline,
              color: accent,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                banner.message,
                style: AppText.body.copyWith(
                  color: AppColors.text,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              key: const Key('banner-action'),
              onPressed: onAction,
              child: Text(offline ? 'Reconnect' : 'Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
