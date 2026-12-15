import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/interactive_tile.dart';

class AchievementsGrid extends StatelessWidget {
  final int streakDays;
  final bool isArabic;

  const AchievementsGrid({
    super.key,
    this.streakDays = 0,
    this.isArabic = true,
  });

  String get _streakLabel {
    if (isArabic) {
      if (streakDays == 1) return 'يوم واحد';
      if (streakDays == 2) return 'يومان';
      return '$streakDays أيام';
    }
    return streakDays == 1 ? '1 day' : '$streakDays days';
  }

  List<Map<String, dynamic>> get _achievements => [
        {
          'label': _streakLabel,
          'icon': Icons.local_fire_department_rounded,
          'color': AppColors.fire,
        },
        {
          'label': isArabic ? 'أول كورس' : 'First Course',
          'icon': Icons.military_tech_rounded,
          'color': AppColors.warning,
        },
        {
          'label': isArabic ? 'سريع التعلم' : 'Fast Learner',
          'icon': Icons.bolt_rounded,
          'color': AppColors.primaryLight,
        },
        {
          'label': isArabic ? 'قريباً' : 'Coming Soon',
          'icon': Icons.lock_rounded,
          'color': AppColors.textSecondary,
        },
      ];

  @override
  Widget build(BuildContext context) {
    final items = _achievements;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isArabic ? 'الإنجازات' : 'Achievements',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (int i = 0; i < items.length; i++) ...[
              if (i != 0) const SizedBox(width: 10),
              Expanded(
                child: InteractiveTile(
                  accent: items[i]['color'] as Color,
                  style: TileStyle.bounce,
                  radius: 16,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Builder(
                    builder: (context) {
                      final color = items[i]['color'] as Color;
                      final active = InteractiveTileScope.isActive(context);

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AccentIcon(
                            icon: items[i]['icon'] as IconData,
                            accent: color,
                            baseColor: color,
                            size: 26,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            items[i]['label'] as String,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: active ? color : AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
