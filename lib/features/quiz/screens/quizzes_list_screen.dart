import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/interactive_tile.dart';
import '../../../core/widgets/staggered_entrance.dart';
import '../../navigation/widgets/bottom_nav_bar.dart';
import '../../progress/widgets/official_brand_icon.dart';
import 'quiz_screen.dart';

class QuizzesListScreen extends StatelessWidget {
  const QuizzesListScreen({super.key});

  static const List<Map<String, dynamic>> _tracks = [
    {
      'name': 'Flutter Development',
      'titleAr': 'تطوير تطبيقات Flutter',
      'titleEn': 'Flutter App Development',
      'category': 'Programming',
      'questions': 10,
      'durationAr': '15 دقيقة',
      'durationEn': '15 mins',
      'levelAr': 'متوسط',
      'levelEn': 'Intermediate',
    },
    {
      'name': 'UI/UX Design',
      'titleAr': 'تصميم واجهات UI/UX',
      'titleEn': 'UI/UX Design Essentials',
      'category': 'Design',
      'questions': 8,
      'durationAr': '10 دقائق',
      'durationEn': '10 mins',
      'levelAr': 'مبتدئ',
      'levelEn': 'Beginner',
    },
    {
      'name': 'Python Programming',
      'titleAr': 'برمجة بايثون والذكاء الاصطناعي',
      'titleEn': 'Python & AI Fundamentals',
      'category': 'Programming',
      'questions': 8,
      'durationAr': '12 دقيقة',
      'durationEn': '12 mins',
      'levelAr': 'مبتدئ',
      'levelEn': 'Beginner',
    },
    {
      'name': 'Digital Marketing',
      'titleAr': 'التسويق الرقمي وإدارة الحملات',
      'titleEn': 'Digital Marketing & Growth',
      'category': 'Marketing',
      'questions': 8,
      'durationAr': '10 دقائق',
      'durationEn': '10 mins',
      'levelAr': 'مبتدئ',
      'levelEn': 'Beginner',
    },
    {
      'name': 'Data Analysis',
      'titleAr': 'تحليل البيانات والإحصاء',
      'titleEn': 'Data Analysis & Statistics',
      'category': 'Data',
      'questions': 8,
      'durationAr': '12 دقيقة',
      'durationEn': '12 mins',
      'levelAr': 'متوسط',
      'levelEn': 'Intermediate',
    },
    {
      'name': 'Graphic Design',
      'titleAr': 'التصميم الجرافيكي والهوية البصرية',
      'titleEn': 'Graphic Design & Branding',
      'category': 'Graphic',
      'questions': 8,
      'durationAr': '10 دقائق',
      'durationEn': '10 mins',
      'levelAr': 'مبتدئ',
      'levelEn': 'Beginner',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppNotifier.instance,
      builder: (context, _) {
        final isArabic = AppNotifier.instance.isArabic;

        return Directionality(
          textDirection: AppNotifier.instance.textDirection,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              bottom: false,
              child: ListView(
                padding: EdgeInsetsDirectional.fromSTEB(
                  16,
                  14,
                  16,
                  BottomNavBar.scrollBottomPadding(context),
                ),
                children: [
                  // Header
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.quizzesTitle,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.quizzesSubtitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Tracks List
                  for (int i = 0; i < _tracks.length; i++) ...[
                    StaggeredEntrance(
                      index: i,
                      child: _QuizTrackCard(
                        track: _tracks[i],
                        isArabic: isArabic,
                        onStart: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QuizScreen(
                                courseName: _tracks[i]['name'] as String,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuizTrackCard extends StatelessWidget {
  final Map<String, dynamic> track;
  final bool isArabic;
  final VoidCallback onStart;

  const _QuizTrackCard({
    required this.track,
    required this.isArabic,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final title = isArabic
        ? track['titleAr'] as String
        : track['titleEn'] as String;
    final duration = isArabic
        ? track['durationAr'] as String
        : track['durationEn'] as String;
    final level = isArabic
        ? track['levelAr'] as String
        : track['levelEn'] as String;
    final questionsLabel = isArabic ? 'أسئلة' : 'Questions';
    final accent = Accents.forCourse(
      title: track['name'] as String,
      category: track['category'] as String,
    );

    return InteractiveTile(
      accent: accent,
      style: TileStyle.lift,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onStart,
      child: Builder(
        builder: (tileContext) {
          final isActive = InteractiveTileScope.isActive(tileContext);
          return Row(
            children: [
              // Famous Official Logo
              OfficialBrandIcon(
                title: track['name'] as String,
                category: track['category'] as String,
                size: 46,
              ),
              const SizedBox(width: 12),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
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
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${track['questions']} $questionsLabel',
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
                          duration,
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
                          level,
                          style: TextStyle(
                            color: isActive ? accent : AppColors.primaryLight,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Start Button
              GradientButton(
                onPressed: onStart,
                borderRadius: 12,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  isArabic ? 'ابدأ' : 'Start',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
