import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/interactive_tile.dart';

class AchievementsGrid extends StatelessWidget {
  const AchievementsGrid({super.key});

  static const List<Map<String, dynamic>> _achievements = [
    {
      'label': '0 أيام',
      'icon': Icons.local_fire_department_rounded,
      'color': AppColors.fire,
    },
    {
      'label': 'أول كورس',
      'icon': Icons.military_tech_rounded,
      'color': AppColors.warning,
    },
    {
      'label': 'سريع التعلم',
      'icon': Icons.bolt_rounded,
      'color': AppColors.primaryLight,
    },
    {
      'label': 'قريباً',
      'icon': Icons.lock_rounded,
      'color': AppColors.textSecondary,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'الإنجازات',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (int i = 0; i < _achievements.length; i++) ...[
              if (i != 0) const SizedBox(width: 10),
              Expanded(
                child: InteractiveTile(
                  accent: _achievements[i]['color'] as Color,
                  style: TileStyle.bounce,
                  radius: 16,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Builder(
                    builder: (context) {
                      final color = _achievements[i]['color'] as Color;
                      final active = InteractiveTileScope.isActive(context);

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AccentIcon(
                            icon: _achievements[i]['icon'] as IconData,
                            accent: color,
                            baseColor: color,
                            size: 26,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _achievements[i]['label'] as String,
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
