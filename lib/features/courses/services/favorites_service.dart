import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/app_notifier.dart';
import '../../auth/services/auth_service.dart';

class FavoritesService {
  static final Set<int> _favoriteCourseIds = {};
  static bool _hasLoaded = false;
  static String? _loadedForUserId;

  static SupabaseClient? get _safeClient {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static String _prefsKey(String? userId) =>
      'eduflow_favorites_${userId ?? 'guest'}';

  /// Clear cached favorites on logout/account removal
  static void clearCache() {
    _favoriteCourseIds.clear();
    _hasLoaded = false;
    _loadedForUserId = null;
  }

  /// Synchronous check against local in-memory cache
  static bool isFavoriteSync(int courseId) {
    return _favoriteCourseIds.contains(courseId);
  }

  /// Ensure favorites are loaded from local storage & Supabase for current user
  static Future<void> _ensureLoaded() async {
    final user = AuthService.currentUser;
    final currentUserId = user?.id;

    if (_hasLoaded && _loadedForUserId == currentUserId) {
      return;
    }

    _favoriteCourseIds.clear();
    _loadedForUserId = currentUserId;

    // 1. Load from on-device SharedPreferences (persists across app restarts & offline)
    bool hasLocalSavedKey = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _prefsKey(currentUserId);
      if (prefs.containsKey(key)) {
        hasLocalSavedKey = true;
        final saved = prefs.getStringList(key) ?? const [];
        for (final s in saved) {
          final id = int.tryParse(s);
          if (id != null) _favoriteCourseIds.add(id);
        }
      }
    } catch (e) {
      debugPrint('Load local favorites note: $e');
    }

    // 2. If no local key yet (e.g. fresh install / new device), hydrate from Supabase
    if (!hasLocalSavedKey && user != null) {
      // 2a. Check Supabase Auth user metadata (always available, no extra table needed)
      final metaIds = user.userMetadata?['favorite_course_ids'];
      if (metaIds is List) {
        for (final item in metaIds) {
          final id = (item is num)
              ? item.toInt()
              : int.tryParse(item.toString());
          if (id != null) _favoriteCourseIds.add(id);
        }
      }

      // 2b. Also check Supabase `favorites` table if it exists
      final client = _safeClient;
      if (client != null) {
        try {
          final data = await client
              .from('favorites')
              .select('course_id')
              .eq('user_id', user.id);

          for (final row in (data as List)) {
            final id = (row['course_id'] as num?)?.toInt();
            if (id != null) _favoriteCourseIds.add(id);
          }
        } catch (e) {
          debugPrint('Fetch favorites table note: $e');
        }
      }

      // Cache hydrated remote favorites locally on device
      if (_favoriteCourseIds.isNotEmpty) {
        await _saveToLocalPrefs(currentUserId);
      }
    }

    _hasLoaded = true;
  }

  static Future<void> _saveToLocalPrefs(String? userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _prefsKey(userId),
        _favoriteCourseIds.map((id) => id.toString()).toList(),
      );
    } catch (e) {
      debugPrint('Save local favorites note: $e');
    }
  }

  static Future<void> _syncRemoteMetadata() async {
    final user = AuthService.currentUser;
    final client = _safeClient;
    if (user == null || client == null) return;

    try {
      await client.auth.updateUser(
        UserAttributes(
          data: {'favorite_course_ids': _favoriteCourseIds.toList()},
        ),
      );
    } catch (e) {
      debugPrint('Sync favorite metadata note: $e');
    }
  }

  /// Check if a specific course is in the user's favorites
  static Future<bool> isFavorite(int courseId) async {
    await _ensureLoaded();
    return _favoriteCourseIds.contains(courseId);
  }

  /// Fetch all favorite course IDs for the current user
  static Future<Set<int>> getFavoriteCourseIds() async {
    await _ensureLoaded();
    return Set<int>.from(_favoriteCourseIds);
  }

  /// Toggle favorite status for a course and return the new state
  static Future<bool> toggleFavorite(int courseId) async {
    await _ensureLoaded();
    final bool willBeFavorite = !_favoriteCourseIds.contains(courseId);
    if (willBeFavorite) {
      _favoriteCourseIds.add(courseId);
    } else {
      _favoriteCourseIds.remove(courseId);
    }

    final user = AuthService.currentUser;
    final client = _safeClient;

    // Persist locally immediately so it survives closing/restarting the app
    await _saveToLocalPrefs(user?.id);

    // Sync to Supabase user metadata (persists across devices/reinstalls)
    await _syncRemoteMetadata();

    // Also sync to Supabase `favorites` table if configured
    if (user != null && client != null) {
      try {
        if (willBeFavorite) {
          await client.from('favorites').upsert({
            'user_id': user.id,
            'course_id': courseId,
          });
        } else {
          await client
              .from('favorites')
              .delete()
              .eq('user_id', user.id)
              .eq('course_id', courseId);
        }
      } catch (e) {
        debugPrint('Toggle favorite table note: $e');
      }
    }

    AppNotifier.instance.notifyProgressChanged();
    return willBeFavorite;
  }

  /// Remove a specific course from favorites
  static Future<void> removeFavorite(int courseId) async {
    await _ensureLoaded();
    if (!_favoriteCourseIds.contains(courseId)) return;
    _favoriteCourseIds.remove(courseId);

    final user = AuthService.currentUser;
    final client = _safeClient;

    await _saveToLocalPrefs(user?.id);
    await _syncRemoteMetadata();

    if (user != null && client != null) {
      try {
        await client
            .from('favorites')
            .delete()
            .eq('user_id', user.id)
            .eq('course_id', courseId);
      } catch (e) {
        debugPrint('Remove favorite table note: $e');
      }
    }

    AppNotifier.instance.notifyProgressChanged();
  }
}
