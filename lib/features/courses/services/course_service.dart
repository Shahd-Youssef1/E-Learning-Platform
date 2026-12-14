import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/course_model.dart';
import '../../progress/services/user_progress_service.dart';

class CourseService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Fetch real courses directly from Supabase and merge user progress
  static Future<List<CourseModel>> fetchCourses() async {
    try {
      final response = await _client
          .from('courses')
          .select()
          .order('id', ascending: true);

      final progressMap = await UserProgressService.getCourseProgressMap();

      if (response.isNotEmpty) {
        return response.map<CourseModel>((item) {
          final map = Map<String, dynamic>.from(item);
          final id = (map['id'] as num?)?.toInt() ?? 0;
          final userProgress = progressMap[id] ?? 0;

          return CourseModel(
            id: id,
            title: map['title'] as String? ?? '',
            instructor: map['instructor'] as String? ?? '',
            category: map['category'] as String? ?? 'Programming',
            rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
            level: map['level'] as String? ?? 'Beginner',
            hours: (map['hours'] as num?)?.toInt() ?? 0,
            lessons: (map['lessons'] as num?)?.toInt() ?? 0,
            progress: userProgress,
            description: map['description'] as String? ?? '',
          );
        }).toList();
      }
    } catch (e) {
      debugPrint('Error fetching courses from Supabase: $e');
    }

    return [];
  }

  /// Fetch real lessons directly from Supabase for a given course
  static Future<List<Map<String, dynamic>>> fetchLessons(int courseId) async {
    try {
      final response = await _client
          .from('lessons')
          .select()
          .eq('course_id', courseId)
          .order('position', ascending: true);

      if (response.isNotEmpty) {
        return List<Map<String, dynamic>>.from(response);
      }
    } catch (e) {
      debugPrint('Error fetching lessons from Supabase: $e');
    }
    return [];
  }

  /// Get total completed hours for current user
  static Future<int> getUserStudyHours() async {
    final stats = await UserProgressService.getUserStats();
    return stats.studyHours;
  }

  /// Get completed lessons count for current user
  static Future<int> getUserCompletedLessons() async {
    final stats = await UserProgressService.getUserStats();
    return stats.completedLessons;
  }

  /// Get streak days for current user
  static Future<int> getUserStreakDays() async {
    final stats = await UserProgressService.getUserStats();
    return stats.streakDays;
  }

  /// Update video URL for a specific lesson in Supabase
  static Future<bool> updateLessonVideo({
    required int lessonId,
    required String videoUrl,
  }) async {
    try {
      await _client
          .from('lessons')
          .update({'video_url': videoUrl.trim()})
          .eq('id', lessonId);
      return true;
    } catch (e) {
      debugPrint('Error updating lesson video in Supabase: $e');
      return false;
    }
  }

  /// Upload video directly to Supabase Storage bucket 'course-videos' and link to lesson
  static Future<String?> uploadAndLinkLessonVideo({
    required int courseId,
    required int lessonId,
    required Uint8List videoBytes,
    required String fileName,
  }) async {
    try {
      final storagePath = 'course_$courseId/lesson_${lessonId}_$fileName';

      // 1. Upload to Supabase Storage
      await _client.storage.from('course-videos').uploadBinary(
            storagePath,
            videoBytes,
            fileOptions: const FileOptions(
              contentType: 'video/mp4',
              upsert: true,
            ),
          );

      // 2. Get Public Streaming URL
      final publicUrl =
          _client.storage.from('course-videos').getPublicUrl(storagePath);

      // 3. Save into lessons table
      await updateLessonVideo(lessonId: lessonId, videoUrl: publicUrl);

      return publicUrl;
    } catch (e) {
      debugPrint('Error uploading video to Supabase Storage: $e');
      return null;
    }
  }
}
