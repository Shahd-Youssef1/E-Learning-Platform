import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_nav_item.dart';

class SettingsBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final bool isDark;
  final bool isArabic;

  const SettingsBottomBar({
    super.key,
    this.currentIndex = 4,
    this.onTap,
    this.isDark = true,
    this.isArabic = true,
  });

  @override
  Widget build(BuildContext context) {
    const navBorder = AppColors.border;

    final items = [
      (isArabic ? 'الرئيسية' : 'Home', Icons.home_rounded, Icons.home_outlined, Accents.home),
      (isArabic ? 'الكورسات' : 'Courses', Icons.menu_book_rounded, Icons.menu_book_outlined, Accents.courses),
      (isArabic ? 'تقدمي' : 'Progress', Icons.access_time_filled_rounded, Icons.access_time_rounded, Accents.progress),
      (isArabic ? 'الاختبارات' : 'Quizzes', Icons.assignment_rounded, Icons.assignment_outlined, Accents.quizzes),
      (isArabic ? 'حسابي' : 'Profile', Icons.person_rounded, Icons.person_outline_rounded, Accents.account),
    ];

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgMid.withValues(alpha: 0.92),
            border: const Border(top: BorderSide(color: navBorder, width: 1)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 62),
                child: Row(
                  textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(items.length, (i) {
                    final (label, activeIcon, icon, accent) = items[i];
                    return AnimatedNavItem(
                      icon: icon,
                      activeIcon: activeIcon,
                      label: label,
                      isSelected: i == currentIndex,
                      accent: accent,
                      onTap: () => onTap?.call(i),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
