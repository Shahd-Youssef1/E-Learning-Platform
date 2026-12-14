import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/app_notifier.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/gradient_progress_bar.dart';
import '../../../core/widgets/interactive_tile.dart';
import '../../../models/course_model.dart';

class ContinueLearningCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onContinue;

  const ContinueLearningCard({
    super.key,
    required this.course,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = AppNotifier.instance.isArabic;
    final isNew = course.progress == 0;
    final remainingLessons = (course.lessons * (1 - course.progress / 100)).round();

    return InteractiveTile(
      accent: Accents.home,
      style: TileStyle.lift,
      radius: 20,
      showSurface: false,
      onTap: onContinue,
      child: Container(
        padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: AppGradients.card,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isNew
                ? (isArabic ? 'ابدأ التعلم' : 'Start Learning')
                : (isArabic ? 'استمر في التعلم' : 'Continue Learning'),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),

          Text(
            course.title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),

          GradientProgressBar(
            value: course.progress / 100,
            trackColor: Colors.white24,
            gradient: const LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [Colors.white, Color(0xFFE9D5FF)],
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GradientButton(
                onPressed: onContinue,
                borderRadius: 20,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isNew
                          ? (isArabic ? 'ابدأ الآن' : 'Start Now')
                          : (isArabic ? 'متابعة' : 'Continue'),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.textPrimary,
                      size: 17,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  isNew
                      ? (isArabic ? '0% · ${course.lessons} درس متاح' : '0% · ${course.lessons} lessons available')
                      : (isArabic ? '${course.progress}% · متبقي $remainingLessons درس' : '${course.progress}% · $remainingLessons left'),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}
