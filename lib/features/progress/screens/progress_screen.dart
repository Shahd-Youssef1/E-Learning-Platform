import 'package:flutter/material.dart';
import '../../../core/theme/accent_colors.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/interactive_tile.dart';
import '../../../core/widgets/staggered_entrance.dart';
import '../../../models/course_model.dart';
import '../../courses/services/course_service.dart';
import '../../navigation/widgets/bottom_nav_bar.dart';
import '../services/user_progress_service.dart';
import '../widgets/achievements_grid.dart';
import '../widgets/circular_goal_indicator.dart';
import '../widgets/progress_course_card.dart';
import '../widgets/weekly_activity_chart.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late Future<List<CourseModel>> _coursesFuture;
  late Future<UserStats> _statsFuture;
  int _lastTick = -1;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _coursesFuture = CourseService.fetchCourses();
    _statsFuture = UserProgressService.getUserStats();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppNotifier.instance,
      builder: (context, _) {
        if (_lastTick != AppNotifier.instance.progressUpdateTick) {
          _lastTick = AppNotifier.instance.progressUpdateTick;
          _coursesFuture = CourseService.fetchCourses();
          _statsFuture = UserProgressService.getUserStats();
        }

        final isArabic = AppNotifier.instance.isArabic;

        return Directionality(
          textDirection: AppNotifier.instance.textDirection,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              bottom: false,
              child: RefreshIndicator(
                color: AppColors.primaryLight,
                backgroundColor: AppColors.surface,
                onRefresh: () async {
                  setState(() {
                    _loadData();
                  });
                  await Future.wait([_coursesFuture, _statsFuture]);
                },
                child: FutureBuilder<List<dynamic>>(
                  future: Future.wait([_coursesFuture, _statsFuture]),
                  builder: (context, snapshot) {
                    final courses =
                        (snapshot.data?[0] as List<CourseModel>?) ?? [];
                    final stats =
                        (snapshot.data?[1] as UserStats?) ?? const UserStats();

                    int totalProgress = 0;
                    for (final c in courses) {
                      totalProgress += c.progress;
                    }
                    final goalPercent = courses.isNotEmpty
                        ? (totalProgress / courses.length).round().clamp(0, 100)
                        : 0;

                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsetsDirectional.fromSTEB(
                        16,
                        14,
                        16,
                        BottomNavBar.scrollBottomPadding(context),
                      ),
                      children: [
                        // Top Header
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.progressTitle,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppStrings.progressSubtitle,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Big Circular Goal Ring (Real calculation!)
                        CircularGoalIndicator(
                          percentage: goalPercent.toDouble(),
                          size: 175,
                        ),
                        const SizedBox(height: 24),

                        // Stats Row (Real Supabase Data!)
                        Row(
                          children: [
                            Expanded(
                              child: _ProgressStatCard(
                                value: '${stats.studyHours}',
                                label: AppStrings.studyHoursStat,
                                accent: Accents.courses,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _ProgressStatCard(
                                value: '${stats.completedLessons}',
                                label: AppStrings.completedLessonsStat,
                                accent: Accents.progress,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _ProgressStatCard(
                                value: '${stats.completedCourses}',
                                label: isArabic ? 'كورسات مكتملة' : 'Completed',
                                accent: Accents.quizzes,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        // Weekly Activity Bar Chart
                        WeeklyActivityChart(
                          totalHours: isArabic
                              ? '${stats.studyHours} ساعة'
                              : '${stats.studyHours} hrs',
                          dayValues: [
                            stats.studyHours > 0 ? 0.3 : 0.0,
                            stats.studyHours > 1 ? 0.6 : 0.0,
                            stats.studyHours > 2 ? 0.8 : 0.0,
                            stats.studyHours > 0 ? 1.0 : 0.0,
                            0.0,
                            0.0,
                            0.0,
                          ],
                        ),
                        const SizedBox(height: 22),

                        // Achievements Grid
                        const AchievementsGrid(),
                        const SizedBox(height: 24),

                        // Current Courses Header
                        Text(
                          isArabic
                              ? 'الكورسات ومتابعة تقدمك'
                              : 'Your Course Progress',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Course Cards with Real Progress!
                        for (int i = 0; i < courses.length; i++) ...[
                          StaggeredEntrance(
                            index: i,
                            child: ProgressCourseCard(course: courses[i]),
                          ),
                          const SizedBox(height: 10),
                        ],

                        const SizedBox(height: 16),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProgressStatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color accent;

  const _ProgressStatCard({
    required this.value,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return InteractiveTile(
      accent: accent,
      style: TileStyle.tilt,
      radius: 20,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Builder(
        builder: (tileContext) {
          final isActive = InteractiveTileScope.isActive(tileContext);
          return Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  color: isActive ? accent : AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isActive
                      ? accent.withValues(alpha: 0.9)
                      : AppColors.textSecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
