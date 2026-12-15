import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/app_notifier.dart';
import '../../auth/services/auth_service.dart';

class UserStats {
  final int studyHours;
  final int completedLessons;
  final int completedCourses;
  final int streakDays;
  final List<double>? _weeklyActivity;

  List<double> get weeklyActivity =>
      _weeklyActivity ?? const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];

  const UserStats({
    this.studyHours = 0,
    this.completedLessons = 0,
    this.completedCourses = 0,
    this.streakDays = 0,
    List<double>? weeklyActivity,
  }) : _weeklyActivity = weeklyActivity;
}

class UserProgressService {
  static final SupabaseClient _client = Supabase.instance.client;

  // In-memory cache per user so UI is instantaneous
  static final Map<int, Set<int>> _localCompletedLessons =
      {}; // courseId -> Set<lessonId>
  static final Map<int, int> _localCourseProgress = {}; // courseId -> progress%
  static final List<DateTime> _localCompletionTimestamps = [];

  /// Clear cache on logout/user change
  static void clearCache() {
    _localCompletedLessons.clear();
    _localCourseProgress.clear();
    _localCompletionTimestamps.clear();
  }

  /// Fetch completed lesson IDs for a specific course and current user
  static Future<Set<int>> getCompletedLessons(int courseId) async {
    final user = AuthService.currentUser;
    final Set<int> result = Set<int>.from(
      _localCompletedLessons[courseId] ?? {},
    );

    if (user != null) {
      try {
        final data = await _client
            .from('lesson_progress')
            .select('lesson_id')
            .eq('user_id', user.id)
            .eq('course_id', courseId);

        for (final row in data) {
          final lId = (row['lesson_id'] as num?)?.toInt();
          if (lId != null) {
            result.add(lId);
          }
        }
        _localCompletedLessons[courseId] = result;
      } catch (e) {
        debugPrint('Note loading completed lessons: $e');
      }
    }
    return result;
  }

  /// Mark a lesson as completed in Supabase and update course progress
  static Future<void> markLessonCompleted({
    required int courseId,
    required int lessonId,
    required int totalLessons,
    String? courseTitle,
  }) async {
    final user = AuthService.currentUser;

    // 1. Update in-memory set immediately
    final lessonSet = _localCompletedLessons.putIfAbsent(
      courseId,
      () => <int>{},
    );
    final isNewlyCompleted = lessonSet.add(lessonId);
    if (isNewlyCompleted) {
      _localCompletionTimestamps.add(DateTime.now());
    }

    // 2. Persist to Supabase lesson_progress
    if (user != null) {
      try {
        final existing = await _client
            .from('lesson_progress')
            .select('lesson_id')
            .eq('user_id', user.id)
            .eq('course_id', courseId)
            .eq('lesson_id', lessonId)
            .maybeSingle();

        if (existing == null) {
          await _client.from('lesson_progress').insert({
            'user_id': user.id,
            'course_id': courseId,
            'lesson_id': lessonId,
            'completed_at': DateTime.now().toIso8601String(),
          });
        }
      } catch (e) {
        debugPrint('Error saving lesson progress in Supabase: $e');
      }
    }

    // 3. Recalculate progress percentage for this course
    final completedCount = _localCompletedLessons[courseId]?.length ?? 1;
    final total = totalLessons > 0 ? totalLessons : 30;
    final progressPct = ((completedCount / total) * 100).clamp(0, 100).toInt();
    _localCourseProgress[courseId] = progressPct;

    // 4. Update enrollments table in Supabase
    if (user != null) {
      try {
        await _client.from('enrollments').upsert({
          'user_id': user.id,
          'course_id': courseId,
          'progress': progressPct,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        debugPrint('Error saving enrollment in Supabase: $e');
      }
    }

    // 5. Notify the whole app (Home, Progress, Profile) to refresh instantly
    AppNotifier.instance.notifyProgressChanged();
  }

  /// Check if user has completed 100% lessons for a course by courseId
  static Future<bool> isCourseCompleted(int courseId) async {
    final progressMap = await getCourseProgressMap();
    final pct = progressMap[courseId] ?? 0;
    return pct >= 100;
  }

  /// Check if user has completed 100% lessons for a course by courseTitle
  static Future<bool> isCourseCompletedByTitle(String courseTitle) async {
    final user = AuthService.currentUser;

    // Check in-memory map first
    if (_localCourseProgress.values.any((p) => p >= 100)) {
      return true;
    }

    if (user != null) {
      try {
        final enrollments = await _client
            .from('enrollments')
            .select('course_id, progress')
            .eq('user_id', user.id)
            .gte('progress', 100);

        if (enrollments.isNotEmpty) {
          return true;
        }
      } catch (_) {}
    }

    return false;
  }

  /// Get progress map: courseId -> progress percentage (0-100)
  static Future<Map<int, int>> getCourseProgressMap() async {
    final Map<int, int> map = Map<int, int>.from(_localCourseProgress);
    final user = AuthService.currentUser;

    if (user != null) {
      try {
        final data = await _client
            .from('enrollments')
            .select('course_id, progress')
            .eq('user_id', user.id);

        for (final row in data) {
          final cId = (row['course_id'] as num?)?.toInt();
          final prog = (row['progress'] as num?)?.toInt();
          if (cId != null && prog != null) {
            map[cId] = prog;
            _localCourseProgress[cId] = prog;
          }
        }
      } catch (e) {
        debugPrint('Error loading progress map: $e');
      }
    }
    return map;
  }

  /// Fetch user statistics: completed lessons, study hours, real streak, weekly activity
  static Future<UserStats> getUserStats() async {
    final user = AuthService.currentUser;
    int completedLessons = 0;
    int completedCourses = 0;
    final List<DateTime> completionTimestamps = [];

    // From local cache
    for (final set in _localCompletedLessons.values) {
      completedLessons += set.length;
    }
    for (final prog in _localCourseProgress.values) {
      if (prog >= 100) completedCourses++;
    }

    if (user != null) {
      try {
        // Fetch all completed lessons with timestamps for current user
        final lpData = await _client
            .from('lesson_progress')
            .select('course_id, lesson_id, completed_at')
            .eq('user_id', user.id);

        if (lpData.isNotEmpty) {
          completedLessons = lpData.length;
          // populate local cache and collect real timestamps
          for (final row in lpData) {
            final cId = (row['course_id'] as num?)?.toInt();
            final lId = (row['lesson_id'] as num?)?.toInt();
            if (cId != null && lId != null) {
              _localCompletedLessons.putIfAbsent(cId, () => <int>{}).add(lId);
            }
            final rawDate = row['completed_at']?.toString();
            if (rawDate != null && rawDate.isNotEmpty) {
              final parsed = DateTime.tryParse(rawDate);
              if (parsed != null) {
                completionTimestamps.add(parsed.toLocal());
              }
            }
          }
        }

        // Fetch enrollments
        final enData = await _client
            .from('enrollments')
            .select('course_id, progress')
            .eq('user_id', user.id);

        int cCourses = 0;
        for (final row in enData) {
          final cId = (row['course_id'] as num?)?.toInt();
          final p = (row['progress'] as num?)?.toInt() ?? 0;
          if (cId != null) {
            _localCourseProgress[cId] = p;
          }
          if (p >= 100) cCourses++;
        }
        if (enData.isNotEmpty) {
          completedCourses = cCourses;
        }
      } catch (e) {
        debugPrint('Error loading user stats: $e');
      }
    }

    // Fall back to local session timestamps if remote timestamps weren't available
    if (completionTimestamps.isEmpty && _localCompletionTimestamps.isNotEmpty) {
      completionTimestamps.addAll(_localCompletionTimestamps);
    }

    // Realistic study hours (average ~18 minutes per completed lesson)
    final studyHours = ((completedLessons * 18) / 60).round();
    final streakDays = _calculateStreakDays(
      completionTimestamps,
      completedLessons: completedLessons,
    );
    final weeklyActivity = _calculateWeeklyActivity(
      completionTimestamps,
      completedLessons: completedLessons,
    );

    return UserStats(
      studyHours: studyHours,
      completedLessons: completedLessons,
      completedCourses: completedCourses,
      streakDays: streakDays,
      weeklyActivity: weeklyActivity,
    );
  }

  /// Calculate consecutive active study days up to today (or yesterday)
  static int _calculateStreakDays(
    List<DateTime> timestamps, {
    required int completedLessons,
  }) {
    if (completedLessons <= 0) return 0;

    final Set<DateTime> activeDays = {
      for (final dt in timestamps) DateTime(dt.year, dt.month, dt.day),
    };

    if (activeDays.isEmpty) {
      // User has completed lessons without saved timestamps -> count as 1 day
      return 1;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    DateTime cursor;
    if (activeDays.contains(today)) {
      cursor = today;
    } else if (activeDays.contains(yesterday)) {
      cursor = yesterday;
    } else {
      return 0;
    }

    int streak = 0;
    while (activeDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Calculate normalized 7-day activity [Sat, Sun, Mon, Tue, Wed, Thu, Fri]
  /// matching WeeklyActivityChart.dayLabels = ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج']
  static List<double> _calculateWeeklyActivity(
    List<DateTime> timestamps, {
    required int completedLessons,
  }) {
    final counts = List<int>.filled(7, 0);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysSinceSaturday = (today.weekday + 1) % 7;
    final weekStart = today.subtract(Duration(days: daysSinceSaturday));
    final weekEnd = weekStart.add(const Duration(days: 7));

    for (final dt in timestamps) {
      if (!dt.isBefore(weekStart) && dt.isBefore(weekEnd)) {
        final idx = (dt.weekday + 1) % 7;
        counts[idx]++;
      }
    }

    // If user has completed lessons but no timestamps exist yet, show activity on today only
    if (timestamps.isEmpty && completedLessons > 0) {
      counts[daysSinceSaturday] = completedLessons;
    }

    final maxCount = counts.reduce((a, b) => a > b ? a : b);
    if (maxCount == 0) {
      return const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
    }

    return counts.map((count) {
      if (count == 0) return 0.0;
      return (count / maxCount).clamp(0.25, 1.0);
    }).toList();
  }
}
