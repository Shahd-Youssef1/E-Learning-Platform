import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/widgets/interactive_tile.dart';

class CategoriesGrid extends StatelessWidget {
  final ValueChanged<String> onSelect;

  const CategoriesGrid({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final isArabic = AppNotifier.instance.isArabic;
    final categories = [
      {
        'key': 'Programming',
        'name': isArabic ? 'برمجة' : 'Coding',
        'icon': Icons.laptop_chromebook_rounded,
        'color': Accents.programming,
      },
      {
        'key': 'Marketing',
        'name': isArabic ? 'تسويق' : 'Marketing',
        'icon': Icons.campaign_rounded,
        'color': Accents.marketing,
      },
      {
        'key': 'Design',
        'name': isArabic ? 'تصميم' : 'Design',
        'icon': Icons.palette_rounded,
        'color': Accents.design,
      },
      {
        'key': 'Data',
        'name': isArabic ? 'بيانات' : 'Data',
        'icon': Icons.bar_chart_rounded,
        'color': Accents.data,
      },
    ];

    return Row(
      children: [
        for (int i = 0; i < categories.length; i++) ...[
          if (i != 0) const SizedBox(width: 10),
          Expanded(
            child: InteractiveTile(
              accent: categories[i]['color'] as Color,
              style: TileStyle.bounce,
              radius: 16,
              padding: const EdgeInsets.symmetric(vertical: 14),
              onTap: () => onSelect(categories[i]['key'] as String),
              child: Builder(
                builder: (context) {
                  final catAccent = categories[i]['color'] as Color;
                  final active = InteractiveTileScope.isActive(context);

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AccentIcon(
                        icon: categories[i]['icon'] as IconData,
                        accent: catAccent,
                        baseColor: catAccent.withValues(alpha: 0.85),
                        size: 26,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        categories[i]['name'] as String,
                        style: TextStyle(
                          color: active ? catAccent : AppColors.textPrimary,
                          fontSize: 12,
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
    );
  }
}
