import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_routes.dart';
import '../../../core/widgets/gradient_progress_bar.dart';
import '../../../core/widgets/interactive_tile.dart';
import '../../../models/course_model.dart';
import 'official_brand_icon.dart';

class ProgressCourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback? onTap;

  const ProgressCourseCard({
    super.key,
    required this.course,
    this.onTap,
  });

  String _formatLevel(String level) {
    switch (level.toLowerCase().trim()) {
      case 'beginner':
        return 'مبتدئ';
      case 'intermediate':
        return 'متوسط';
      case 'advanced':
        return 'متقدم';
      default:
        return level;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Accents.forCourse(
      title: course.title,
      category: course.category,
    );

    return InteractiveTile(
      accent: accent,
      style: TileStyle.lift,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap ??
          () => Navigator.pushNamed(
                context,
                AppRoutes.courseDetails,
                arguments: course,
              ),
      child: Builder(
        builder: (tileContext) {
          final isActive = InteractiveTileScope.isActive(tileContext);
          return Row(
            children: [
              // Official Logo
              OfficialBrandIcon(
                title: course.title,
                category: course.category,
              ),
              const SizedBox(width: 14),

              // Middle: Title, details, progress bar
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
                          '${course.lessons} درس',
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
                          _formatLevel(course.level),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GradientProgressBar(
                      value: course.progress / 100,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Percentage badge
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
