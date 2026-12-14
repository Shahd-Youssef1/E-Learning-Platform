import 'package:supabase_flutter/supabase_flutter.dart';
import '../../courses/services/subscription_service.dart';
import '../../progress/services/user_progress_service.dart';

class ProfileService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Get the current user's profile from the profiles table
  static Future<Map<String, dynamic>?> getProfile() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    try {
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return data;
    } catch (_) {
      return null;
    }
  }

  /// Get the number of enrolled courses
  static Future<int> getEnrolledCoursesCount() async {
    try {
      final set = await SubscriptionService.getEnrolledCourseIds();
      return set.length;
    } catch (_) {
      return 0;
    }
  }

  /// Get certificates for the current user
  static Future<List<Map<String, dynamic>>> getCertificates() async {
    final userId = _client.auth.currentUser?.id;
    try {
      if (userId != null) {
        final data = await _client
            .from('certificates')
            .select()
            .eq('user_id', userId)
            .order('issued_at', ascending: false);
        return List<Map<String, dynamic>>.from(data);
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  /// Get user skills/progress
  static Future<List<Map<String, dynamic>>> getUserSkills() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    try {
      final data = await _client
          .from('user_skills')
          .select()
          .eq('user_id', userId)
          .order('percentage', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (_) {
      return [];
    }
  }

  /// Get total learning hours from completed lessons
  static Future<double> getTotalLearningHours() async {
    try {
      final stats = await UserProgressService.getUserStats();
      return stats.studyHours.toDouble();
    } catch (_) {
      return 0;
    }
  }
}
