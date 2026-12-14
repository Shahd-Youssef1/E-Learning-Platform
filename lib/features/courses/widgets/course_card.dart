import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/gradient_progress_bar.dart';
import '../../../core/widgets/interactive_tile.dart';
import '../../../models/course_model.dart';
import '../screens/course_details_screen.dart';

IconData getCategoryIcon(String category) {
  final cat = category.toLowerCase();
  if (cat.contains('design') || cat.contains('تصميم')) {
    return Icons.palette_rounded;
  }
  if (cat.contains('program') ||
      cat.contains('برمج') ||
      cat.contains('flutter') ||
      cat.contains('python')) {
    return Icons.laptop_chromebook_rounded;
  }
  if (cat.contains('market') || cat.contains('تسويق')) {
    return Icons.campaign_rounded;
  }
  if (cat.contains('data') || cat.contains('بيانات')) {
    return Icons.bar_chart_rounded;
  }
  return Icons.school_rounded;
}

Color getCategoryColor(String category) {
  final cat = category.toLowerCase();
  if (cat.contains('design') || cat.contains('تصميم')) {
    return AppColors.catDesign;
  }
  if (cat.contains('program') ||
      cat.contains('برمج') ||
      cat.contains('flutter') ||
      cat.contains('python')) {
    return AppColors.catProgramming;
  }
  if (cat.contains('market') || cat.contains('تسويق')) {
    return AppColors.catMarketing;
  }
  if (cat.contains('data') || cat.contains('بيانات')) {
    return AppColors.catData;
  }
  return AppColors.primaryMedium;
}

String formatLevel(String level) {
  final isArabic = AppNotifier.instance.isArabic;
  switch (level.toLowerCase().trim()) {
    case 'beginner':
      return isArabic ? 'مبتدئ' : 'Beginner';
    case 'intermediate':
      return isArabic ? 'متوسط' : 'Intermediate';
    case 'advanced':
      return isArabic ? 'متقدم' : 'Advanced';
    default:
      return level;
  }
}

void openCourseDetails(BuildContext context, CourseModel course) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => CourseDetailsScreen(course: course)),
  );
}

class CourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback? onTap;

  const CourseCard({super.key, required this.course, this.onTap});

  @override
  Widget build(BuildContext context) {
    final iconColor = getCategoryColor(course.category);
    final accent = Accents.forCourse(
      title: course.title,
      category: course.category,
    );

    return InteractiveTile(
      accent: accent,
      style: TileStyle.lift,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap ?? () => openCourseDetails(context, course),
      child: Builder(
        builder: (tileContext) {
          final isActive = InteractiveTileScope.isActive(tileContext);
          return Row(
            children: [
              // Category icon in rounded dark container
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surfacePurple,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isActive
                        ? accent.withValues(alpha: 0.45)
                        : AppColors.border,
                  ),
                ),
                child: AccentIcon(
                  icon: getCategoryIcon(course.category),
                  baseColor: iconColor,
                  accent: accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),

              // Title, details, progress bar
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isActive ? accent : AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          course.instructor,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        const Text(
                          '·',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        Text(
                          '${course.lessons} ${AppStrings.lessons}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        const Text(
                          '·',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${course.rating}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.star_rounded,
                              size: 13,
                              color: AppColors.warning,
                            ),
                          ],
                        ),
                        const Text(
                          '·',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        Text(
                          formatLevel(course.level),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GradientProgressBar(value: course.progress / 100),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Progress % badge
              Text(
                '${course.progress}%',
                style: TextStyle(
                  color: isActive
                      ? accent
                      : (course.progress > 0
                          ? AppColors.primaryLight
                          : AppColors.textSecondary),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
