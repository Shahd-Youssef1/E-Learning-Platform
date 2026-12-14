import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';

class SkillGrid extends StatelessWidget {
  final ValueChanged<String> onSelect;

  const SkillGrid({super.key, required this.onSelect});

  static const _skills = [
    ('AI', Icons.smart_toy_outlined),
    ('Cloud', Icons.cloud_outlined),
    ('Security', Icons.lock_outline_rounded),
    ('Mobile', Icons.phone_android_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < _skills.length; i++) ...[
          if (i != 0) const SizedBox(width: 10),
          Expanded(
            child: GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
              borderRadius: 16,
              onTap: () => onSelect(_skills[i].$1),
              child: Column(
                children: [
                  Icon(_skills[i].$2, color: AppColors.primaryLight, size: 28),
                  const SizedBox(height: 6),
                  Text(
                    _skills[i].$1,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
