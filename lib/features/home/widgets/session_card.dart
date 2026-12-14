import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/interactive_tile.dart';

class SessionCard extends StatelessWidget {
  final VoidCallback onRegister;
  final String? title;
  final String? timeAndSpeaker;

  const SessionCard({
    super.key,
    required this.onRegister,
    this.title,
    this.timeAndSpeaker,
  });

  @override
  Widget build(BuildContext context) {
    final displayTitle = title ?? AppStrings.liveSessionTitle;
    final displayTime = timeAndSpeaker ?? AppStrings.liveSessionSub;

    return InteractiveTile(
      accent: AppColors.live,
      style: TileStyle.lift,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onRegister,
      child: Builder(
        builder: (context) {
          final active = InteractiveTileScope.isActive(context);

          return Row(
            children: [
              // Live vector icon in dark rounded container
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.live.withValues(alpha: active ? 0.24 : 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.live.withValues(alpha: active ? 0.6 : 0.3),
                  ),
                ),
                child: Center(
                  child: AccentIcon(
                    icon: Icons.sensors_rounded,
                    accent: AppColors.live,
                    baseColor: AppColors.live.withValues(alpha: 0.85),
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Details (Title & Time)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active ? AppColors.live : AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      displayTime,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Register Gradient Button
              GradientButton(
                onPressed: onRegister,
                borderRadius: 20,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: Text(
                  AppNotifier.instance.isArabic ? 'انضم الآن 🔴' : 'Join Live 🔴',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
