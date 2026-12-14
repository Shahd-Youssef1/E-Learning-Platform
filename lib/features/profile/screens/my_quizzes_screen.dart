import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../navigation/screens/main_navigation.dart';
import '../../progress/widgets/official_brand_icon.dart';
import '../../quiz/screens/quiz_screen.dart';
import '../../quiz/services/quiz_service.dart';

class MyQuizzesScreen extends StatefulWidget {
  const MyQuizzesScreen({super.key});

  @override
  State<MyQuizzesScreen> createState() => _MyQuizzesScreenState();
}

class _MyQuizzesScreenState extends State<MyQuizzesScreen> {
  List<Map<String, dynamic>> _attempts = [];

  @override
  void initState() {
    super.initState();
    _loadAttempts();
  }

  void _loadAttempts() {
    setState(() {
      _attempts = QuizService.getAttempts();
    });
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return 'اليوم';
    try {
      final dt = DateTime.parse(rawDate);
      const months = [
        '', 'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
        'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
      ];
      final monthName = dt.month >= 1 && dt.month <= 12 ? months[dt.month] : '';
      return '${dt.day} $monthName ${dt.year}';
    } catch (_) {
      return 'اليوم';
    }
  }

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
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: true,
              leading: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Center(
                  child: AnimatedTapIcon(
                    icon: Icons.arrow_back_rounded,
                    size: 18,
                    useSurface: true,
                    borderRadius: 14,
                    tooltip: isArabic ? 'رجوع' : 'Back',
                    onTap: () => Navigator.pop(context),
                  ),
                ),
              ),
              title: Text(
                AppStrings.quizzesHistoryTitle,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            body: SafeArea(
              child: _attempts.isEmpty
                  ? _buildEmptyState(isArabic)
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _attempts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final attempt = _attempts[index];
                        return _buildQuizCard(attempt, isArabic);
                      },
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuizCard(Map<String, dynamic> item, bool isArabic) {
    final courseName = item['courseName']?.toString() ?? 'الاختبار';
    final score = (item['score'] as num?)?.toInt() ?? 0;
    final total = (item['total'] as num?)?.toInt() ?? 0;
    final percentage = total > 0 ? (score / total) * 100 : 0.0;
    final isPassed = percentage >= 50;
    final dateStr = _formatDate(item['date']?.toString());

    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      child: Row(
        children: [
          // Brand Logo
          OfficialBrandIcon(
            title: courseName,
            category: courseName,
            size: 46,
          ),
          const SizedBox(width: 12),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        courseName,
                        textAlign: TextAlign.start,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isPassed
                            ? AppColors.success.withValues(alpha: 0.15)
                            : AppColors.danger.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isPassed
                              ? AppColors.success.withValues(alpha: 0.35)
                              : AppColors.danger.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isPassed ? Icons.star_rounded : Icons.refresh_rounded,
                            size: 12,
                            color: isPassed ? AppColors.success : AppColors.danger,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            isPassed
                                ? (isArabic ? 'ناجح' : 'Passed')
                                : (isArabic ? 'يحتاج تحسين' : 'Needs Review'),
                            style: TextStyle(
                              color: isPassed ? AppColors.success : AppColors.danger,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'النتيجة: $score من $total (${percentage.toInt()}%)',
                      style: const TextStyle(
                        color: AppColors.primaryLight,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('·', style: TextStyle(color: AppColors.textSecondary)),
                    Text(
                      dateStr,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Retake button
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            borderRadius: 12,
            color: AppColors.primary.withValues(alpha: 0.16),
            borderColor: AppColors.primary.withValues(alpha: 0.45),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QuizScreen(courseName: courseName),
                ),
              ).then((_) => _loadAttempts());
            },
            child: Text(
              isArabic ? 'إعادة' : 'Retake',
              style: const TextStyle(
                color: AppColors.primaryLight,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isArabic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.16),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
              ),
              child: const Icon(
                Icons.quiz_rounded,
                color: AppColors.primaryLight,
                size: 42,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              AppStrings.noQuizzesHistory,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isArabic
                  ? 'اختر من بين المسارات التعليمية لاختبار معلوماتك وتحدي قدراتك!'
                  : 'Take a quiz from available tracks to test your knowledge!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            GradientButton(
              borderRadius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MainNavigation(initialIndex: 3),
                  ),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.startQuiz,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
