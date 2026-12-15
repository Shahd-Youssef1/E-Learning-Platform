import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_routes.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/staggered_entrance.dart';
import '../../../models/course_model.dart';
import '../../navigation/widgets/bottom_nav_bar.dart';
import '../../auth/services/auth_service.dart';
import '../../courses/screens/courses_screen.dart';
import '../../courses/services/course_service.dart';
import '../../courses/widgets/course_card.dart';
import '../../courses/widgets/search_field.dart';
import '../../notifications/services/notification_service.dart';
import '../../progress/services/user_progress_service.dart';
import '../../search/screens/search_screen.dart';
import '../widgets/categories_grid.dart';
import '../widgets/continue_learning_card.dart';
import '../widgets/session_card.dart';
import '../widgets/stats_row.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    NotificationService.instance.loadNotifications();
  }

  String _getUserGreeting() {
    final user = AuthService.currentUser;
    if (user != null) {
      final meta = user.userMetadata;
      if (meta != null && meta['full_name'] != null) {
        final name = (meta['full_name'] as String).trim();
        if (name.isNotEmpty) return name.split(' ').first;
      }
      if (user.email != null && user.email!.isNotEmpty) {
        return user.email!.split('@').first;
      }
    }
    return AppStrings.userDefault;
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
        final userName = _getUserGreeting();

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
                child: FutureBuilder<List<CourseModel>>(
                  future: _coursesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryLight,
                        ),
                      );
                    }

                    final courses = snapshot.data ?? [];

                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsetsDirectional.fromSTEB(
                        16,
                        12,
                        16,
                        BottomNavBar.scrollBottomPadding(context),
                      ),
                      children: [
                        // Top App Bar / Greeting & Notification
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Greeting
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          '${AppStrings.greeting} $userName',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.waving_hand_rounded,
                                        color: AppColors.warning,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                  Text(
                                    AppStrings.whatToLearnToday,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Notification Bell with Dynamic Unread Badge
                            AnimatedTapIcon(
                              icon: Icons.notifications_rounded,
                              size: 22,
                              useSurface: true,
                              borderRadius: 22,
                              tooltip: AppNotifier.instance.isArabic
                                  ? 'الإشعارات'
                                  : 'Notifications',
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.notifications,
                              ),
                              overlay: PositionedDirectional(
                                top: -2,
                                end: -2,
                                child: AnimatedBuilder(
                                  animation: NotificationService.instance,
                                  builder: (context, _) {
                                    if (NotificationService
                                            .instance
                                            .unreadCount ==
                                        0) {
                                      return const SizedBox.shrink();
                                    }
                                    return Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: AppColors.danger,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.surface,
                                          width: 1.2,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Search Field
                        AppSearchField(
                          hint: AppStrings.homeSearchHint,
                          readOnly: true,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SearchScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Start / Continue Learning Banner
                        if (courses.isNotEmpty) ...[
                          Builder(
                            builder: (context) {
                              final activeCourse = courses.firstWhere(
                                (c) => c.progress > 0 && c.progress < 100,
                                orElse: () => courses.firstWhere(
                                  (c) => c.progress > 0,
                                  orElse: () => courses.first,
                                ),
                              );
                              return Column(
                                children: [
                                  ContinueLearningCard(
                                    course: activeCourse,
                                    onContinue: () => openCourseDetails(
                                      context,
                                      activeCourse,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              );
                            },
                          ),
                        ],

                        // Stats Row (Real Supabase Data)
                        FutureBuilder<UserStats>(
                          future: _statsFuture,
                          builder: (context, statsSnap) {
                            final stats = statsSnap.data ?? const UserStats();
                            return StatsRow(
                              studyHours: stats.studyHours,
                              completedLessons: stats.completedLessons,
                              streakDays: stats.streakDays,
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        // Live Session Card
                        SessionCard(
                          onRegister: () =>
                              Navigator.pushNamed(context, AppRoutes.liveSession),
                        ),
                        const SizedBox(height: 20),

                        // Categories Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppStrings.categories,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CoursesScreen(),
                                ),
                              ),
                              child: Text(
                                AppStrings.viewAll,
                                style: const TextStyle(
                                  color: AppColors.primaryLight,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Categories Grid
                        CategoriesGrid(
                          onSelect: (category) => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  CoursesScreen(initialCategory: category),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Recommended Paths Header
                        Text(
                          AppStrings.recommendedPaths,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Courses list loaded directly from Supabase
                        if (courses.length > 1)
                          for (final entry in courses.skip(1).toList().asMap().entries) ...[
                            StaggeredEntrance(
                              index: entry.key,
                              child: CourseCard(course: entry.value),
                            ),
                            const SizedBox(height: 10),
                          ]
                        else if (courses.isNotEmpty)
                          StaggeredEntrance(
                            index: 0,
                            child: CourseCard(course: courses.first),
                          )
                        else
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Text(
                                AppStrings.noCoursesAvailable,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 12),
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
