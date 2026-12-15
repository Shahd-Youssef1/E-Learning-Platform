import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/app_notifier.dart';
import '../../auth/services/auth_service.dart';
import '../../notifications/models/notification_item.dart';
import '../../notifications/services/notification_service.dart';
import '../../progress/services/user_progress_service.dart';

class SubscriptionService {
  static final SupabaseClient _client = Supabase.instance.client;

  // In-memory set of enrolled course IDs for instant UI responsiveness
  static final Set<int> _enrolledCourseIds = {};

  /// Clear cached enrollments on logout/account removal
  static void clearCache() {
    _enrolledCourseIds.clear();
  }

  /// Check if the user is enrolled in a specific course
  static Future<bool> isEnrolled(int courseId) async {
    if (_enrolledCourseIds.contains(courseId)) return true;

    // Check if user has progress in this course from Supabase
    final progressMap = await UserProgressService.getCourseProgressMap();
    if (progressMap.containsKey(courseId)) {
      _enrolledCourseIds.add(courseId);
      return true;
    }

    final user = AuthService.currentUser;
    if (user != null) {
      try {
        final data = await _client
            .from('enrollments')
            .select('course_id')
            .eq('user_id', user.id)
            .eq('course_id', courseId)
            .maybeSingle();

        if (data != null) {
          _enrolledCourseIds.add(courseId);
          return true;
        }
      } catch (e) {
        debugPrint('isEnrolled check note: $e');
      }
    }

    return _enrolledCourseIds.contains(courseId);
  }

  /// Check cached enrollment state synchronously
  static bool isEnrolledSync(int courseId) {
    return _enrolledCourseIds.contains(courseId);
  }

  /// Enroll / Subscribe the user to a course
  static Future<bool> enrollInCourse(int courseId, {String plan = 'single'}) async {
    _enrolledCourseIds.add(courseId);
    if (plan == 'pro_annual') {
      for (int i = 1; i <= 6; i++) {
        _enrolledCourseIds.add(i);
      }
    }

    final user = AuthService.currentUser;
    if (user != null) {
      try {
        if (plan == 'pro_annual') {
          for (int i = 1; i <= 6; i++) {
            await _client.from('enrollments').upsert({
              'user_id': user.id,
              'course_id': i,
              'progress': 0,
              'updated_at': DateTime.now().toIso8601String(),
            });
          }
        } else {
          await _client.from('enrollments').upsert({
            'user_id': user.id,
            'course_id': courseId,
            'progress': 0,
            'updated_at': DateTime.now().toIso8601String(),
          });
        }
      } catch (e) {
        debugPrint('Enroll in course note: $e');
      }
    }

    final isArabic = AppNotifier.instance.isArabic;
    NotificationService.instance.addNotification(
      NotificationItem(
        id: 'enroll_${courseId}_${DateTime.now().millisecondsSinceEpoch}',
        title: isArabic ? 'تم الاشتراك في الكورس بنجاح' : 'Course Enrolled!',
        subtitle: isArabic
            ? 'يمكنك الآن البدء في مشاهدة الدروس ومتابعة تقدمك'
            : 'You can now start watching lessons and tracking your progress',
        time: isArabic ? 'الآن' : 'Just now',
        type: NotificationType.course,
      ),
    );

    AppNotifier.instance.notifyProgressChanged();
    return true;
  }

  /// Fetch all enrolled course IDs for current user
  static Future<Set<int>> getEnrolledCourseIds() async {
    final user = AuthService.currentUser;

    if (user != null) {
      try {
        final data = await _client
            .from('enrollments')
            .select('course_id')
            .eq('user_id', user.id);

        for (final row in (data as List)) {
          final id = (row['course_id'] as num?)?.toInt();
          if (id != null) {
            _enrolledCourseIds.add(id);
          }
        }
      } catch (_) {}
    }

    return _enrolledCourseIds;
  }
}
