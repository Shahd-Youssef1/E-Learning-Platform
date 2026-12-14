import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/interactive_tile.dart';

class SettingsNavTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDark;
  final Color? accent;

  const SettingsNavTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.trailing,
    this.onTap,
    this.isDark = true,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final tileAccent = accent ?? iconColor;

    return InteractiveTile(
      accent: tileAccent,
      style: TileStyle.slide,
      radius: 14,
      showSurface: false,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Builder(
        builder: (tileContext) {
          final isActive = InteractiveTileScope.isActive(tileContext);
          return Row(
            children: [
              AccentIcon(
                icon: icon,
                baseColor: iconColor,
                accent: tileAccent,
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isActive ? tileAccent : AppColors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (trailing != null) ...[
                trailing!,
                const SizedBox(width: 6),
              ],
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: isActive ? tileAccent : AppColors.textSecondary,
                size: 15,
              ),
            ],
          );
        },
      ),
    );
  }
}
