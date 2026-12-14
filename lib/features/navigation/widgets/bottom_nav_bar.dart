import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/widgets/animated_nav_item.dart';

class BottomNavBar extends StatelessWidget {
  static const double navBarHeight = 78.0;

  static double scrollBottomPadding(BuildContext context) {
    return navBarHeight + MediaQuery.paddingOf(context).bottom + 24;
  }

  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<String> labels = [
    'الرئيسية',
    'الكورسات',
    'تقدمي',
    'الاختبارات',
    'حسابي',
  ];

  static const List<String> labelsEnglish = [
    'Home',
    'Courses',
    'Progress',
    'Quizzes',
    'Profile',
  ];

  static const List<IconData> icons = [
    Icons.home_outlined,
    Icons.menu_book_outlined,
    Icons.access_time_rounded,
    Icons.fact_check_outlined,
    Icons.person_outline_rounded,
  ];

  static const List<IconData> activeIcons = [
    Icons.home_rounded,
    Icons.menu_book_rounded,
    Icons.access_time_filled_rounded,
    Icons.fact_check_rounded,
    Icons.person_rounded,
  ];

  static const List<Color> accents = [
    Accents.home,
    Accents.courses,
    Accents.progress,
    Accents.quizzes,
    Accents.account,
  ];

  @override
  Widget build(BuildContext context) {
    final isArabic = AppNotifier.instance.isArabic;
    final currentLabels = isArabic ? labels : labelsEnglish;

    return Directionality(
      textDirection: AppNotifier.instance.textDirection,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.bgMid.withValues(alpha: 0.92),
              border: const Border(
                top: BorderSide(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 62),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(icons.length, (index) {
                    return AnimatedNavItem(
                      icon: icons[index],
                      activeIcon: activeIcons[index],
                      label: currentLabels[index],
                      isSelected: currentIndex == index,
                      accent: accents[index],
                      onTap: () => onTap(index),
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
