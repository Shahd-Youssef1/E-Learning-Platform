import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/interactive_tile.dart';

class StatsRow extends StatelessWidget {
  final int studyHours;
  final int completedLessons;
  final int streakDays;

  const StatsRow({
    super.key,
    this.studyHours = 0,
    this.completedLessons = 0,
    this.streakDays = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: '$studyHours',
            label: AppStrings.studyHoursStat,
            accent: Accents.courses,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            value: '$completedLessons',
            label: AppStrings.completedLessonsStat,
            accent: Accents.progress,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            value: '$streakDays',
            label: AppStrings.streakDaysStat,
            accent: Accents.marketing,
            trailingIcon: Icons.local_fire_department_rounded,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color accent;
  final IconData? trailingIcon;

  const _StatCard({
    required this.value,
    required this.label,
    required this.accent,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    return InteractiveTile(
      accent: accent,
      style: TileStyle.tilt,
      radius: 20,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Builder(
        builder: (context) {
          final active = InteractiveTileScope.isActive(context);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      color: active ? accent : AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 4),
                    AccentIcon(
                      icon: trailingIcon!,
                      accent: accent,
                      baseColor: AppColors.fire,
                      size: 20,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
