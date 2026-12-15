import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/app_notifier.dart';
import '../../auth/services/auth_service.dart';
import '../../notifications/models/notification_item.dart';
import '../../notifications/services/notification_service.dart';

class CertificateService {
  static final SupabaseClient _client = Supabase.instance.client;

  // In-memory cache of locally completed certificates to ensure instant feedback
  static final List<Map<String, dynamic>> _localCertificates = [];

  /// Clear local certificate cache on logout/account removal
  static void clearCache() {
    _localCertificates.clear();
  }

  /// Get all certificates for the current user (from Supabase + local completions)
  static Future<List<Map<String, dynamic>>> getCertificates() async {
    final List<Map<String, dynamic>> result = List.from(_localCertificates);

    final user = AuthService.currentUser;
    if (user != null) {
      try {
        final data = await _client
            .from('certificates')
            .select()
            .eq('user_id', user.id)
            .order('issued_at', ascending: false);

        for (final row in (data as List)) {
          final map = Map<String, dynamic>.from(row);
          // Avoid duplicate by course title
          final course = map['course']?.toString() ?? '';
          if (!result.any((c) => c['course'] == course)) {
            result.add(map);
          }
        }
      } catch (_) {
        // If Supabase request fails or RLS restricts, fallback to local
      }
    }

    return result;
  }

  /// Issue a certificate when a user completes a course
  static Future<Map<String, dynamic>> issueCertificate({
    required String courseTitle,
    String? studentName,
  }) async {
    final user = AuthService.currentUser;
    final meta = user?.userMetadata;
    final resolvedStudent = studentName ??
        (meta != null && meta['full_name'] != null ? meta['full_name'].toString() : null) ??
        (user?.email != null ? user!.email!.split('@').first : 'أحمد محمد');

    final now = DateTime.now();
    final certId = 'EF-2026-${(1000 + _localCertificates.length + 1).toString().padLeft(4, '0')}';

    final certData = {
      'id': certId,
      'user_id': user?.id,
      'course': courseTitle,
      'student': resolvedStudent,
      'issued_at': now.toIso8601String(),
    };

    // Store in local cache if not already present
    final existingIndex = _localCertificates.indexWhere((c) => c['course'] == courseTitle);
    if (existingIndex == -1) {
      _localCertificates.insert(0, certData);
    }

    // Try inserting into Supabase
    if (user != null) {
      try {
        await _client.from('certificates').insert({
          'user_id': user.id,
          'course': courseTitle,
          'student': resolvedStudent,
          'issued_at': now.toIso8601String(),
        });
      } catch (_) {
        // Handled gracefully via local cache
      }
    }

    final isArabic = AppNotifier.instance.isArabic;
    NotificationService.instance.addNotification(
      NotificationItem(
        id: 'cert_$certId',
        title: isArabic ? 'شهادتك جاهزة!' : 'Your Certificate is Ready!',
        subtitle: isArabic
            ? 'تهانينا! تم إصدار شهادتك المعتمدة لكورس $courseTitle'
            : 'Congrats! Your verified certificate for $courseTitle is ready',
        time: isArabic ? 'الآن' : 'Just now',
        type: NotificationType.certificate,
      ),
    );

    return certData;
  }

  /// Check if user already has a certificate for a given course
  static bool hasCertificate(String courseTitle) {
    return _localCertificates.any((c) => c['course'] == courseTitle);
  }
}
