import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/app_notifier.dart';
import '../../auth/services/auth_service.dart';
import '../models/notification_item.dart';

class NotificationService extends ChangeNotifier {
  static final NotificationService instance = NotificationService._internal();

  NotificationService._internal();

  final List<NotificationItem> _items = [];
  bool _hasLoaded = false;
  String? _loadedForUserId;

  List<NotificationItem> get items => List.unmodifiable(_items);

  int get unreadCount => _items.where((i) => !i.isRead).length;

  static SupabaseClient? get _safeClient {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static String _prefsKey(String? userId) =>
      'eduflow_notifications_${userId ?? 'guest'}';

  /// Clear cached notifications on logout
  void clearCache() {
    _items.clear();
    _hasLoaded = false;
    _loadedForUserId = null;
    notifyListeners();
  }

  /// Load real notifications from local storage & Supabase `notifications` table
  Future<void> loadNotifications({bool forceRefresh = false}) async {
    final user = AuthService.currentUser;
    final currentUserId = user?.id;

    if (!forceRefresh && _hasLoaded && _loadedForUserId == currentUserId) {
      return;
    }

    _loadedForUserId = currentUserId;
    final List<NotificationItem> loaded = [];

    // 1. Load saved local real notifications (e.g. enrollments, certificates)
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey(currentUserId));
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        for (final entry in decoded) {
          if (entry is Map<String, dynamic>) {
            loaded.add(_fromJson(entry));
          }
        }
      }
    } catch (e) {
      debugPrint('Load local notifications note: $e');
    }

    // 2. Fetch real notifications from Supabase `notifications` table (if any exist)
    final client = _safeClient;
    if (user != null && client != null) {
      try {
        final data = await client
            .from('notifications')
            .select()
            .eq('user_id', user.id)
            .order('created_at', ascending: false);

        for (final row in (data as List)) {
          final id = row['id']?.toString() ?? '';
          if (id.isEmpty || loaded.any((n) => n.id == id)) continue;
          loaded.add(
            NotificationItem(
              id: id,
              title: row['title']?.toString() ?? '',
              subtitle:
                  row['subtitle']?.toString() ??
                  row['message']?.toString() ??
                  '',
              time: _formatTime(row['created_at']?.toString()),
              type: _parseType(row['type']?.toString()),
              isRead: row['is_read'] == true,
            ),
          );
        }
      } catch (e) {
        debugPrint('Fetch Supabase notifications note: $e');
      }
    }

    _items
      ..clear()
      ..addAll(loaded);
    _hasLoaded = true;
    notifyListeners();
  }

  Future<void> _persistLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = AuthService.currentUser?.id;
      final encoded = jsonEncode(_items.map(_toJson).toList());
      await prefs.setString(_prefsKey(userId), encoded);
    } catch (e) {
      debugPrint('Save local notifications note: $e');
    }
  }

  /// Add a new real notification (persisted locally + synced to Supabase if configured)
  Future<void> addNotification(NotificationItem item) async {
    await loadNotifications();
    _items.removeWhere((n) => n.id == item.id);
    _items.insert(0, item);
    notifyListeners();
    await _persistLocal();

    final user = AuthService.currentUser;
    final client = _safeClient;
    if (user != null && client != null) {
      try {
        await client.from('notifications').insert({
          'user_id': user.id,
          'title': item.title,
          'message': item.subtitle,
          'type': item.type.name,
          'is_read': item.isRead,
        });
      } catch (e) {
        debugPrint('Insert Supabase notification note: $e');
      }
    }
  }

  Future<void> markAllAsRead() async {
    for (final item in _items) {
      item.isRead = true;
    }
    notifyListeners();
    await _persistLocal();

    final user = AuthService.currentUser;
    final client = _safeClient;
    if (user != null && client != null) {
      try {
        await client
            .from('notifications')
            .update({'is_read': true})
            .eq('user_id', user.id);
      } catch (_) {}
    }
  }

  Future<void> markAsRead(String id) async {
    final index = _items.indexWhere((i) => i.id == id);
    if (index != -1 && !_items[index].isRead) {
      _items[index].isRead = true;
      notifyListeners();
      await _persistLocal();

      final user = AuthService.currentUser;
      final client = _safeClient;
      if (user != null && client != null) {
        try {
          await client
              .from('notifications')
              .update({'is_read': true})
              .eq('id', id)
              .eq('user_id', user.id);
        } catch (_) {}
      }
    }
  }

  static NotificationType _parseType(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'live':
        return NotificationType.live;
      case 'badge':
        return NotificationType.badge;
      case 'certificate':
        return NotificationType.certificate;
      case 'reminder':
        return NotificationType.reminder;
      default:
        return NotificationType.course;
    }
  }

  static String _formatTime(String? iso) {
    final isArabic = AppNotifier.instance.isArabic;
    if (iso == null || iso.isEmpty) {
      return isArabic ? 'الآن' : 'Just now';
    }
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return isArabic ? 'الآن' : 'Just now';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return isArabic ? 'الآن' : 'Just now';
    if (diff.inMinutes < 60) {
      return isArabic ? 'قبل ${diff.inMinutes} د' : '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return isArabic ? 'قبل ${diff.inHours} س' : '${diff.inHours}h ago';
    }
    return isArabic ? 'قبل ${diff.inDays} يوم' : '${diff.inDays}d ago';
  }

  static Map<String, dynamic> _toJson(NotificationItem item) => {
    'id': item.id,
    'title': item.title,
    'subtitle': item.subtitle,
    'time': item.time,
    'type': item.type.name,
    'isRead': item.isRead,
  };

  static NotificationItem _fromJson(Map<String, dynamic> map) =>
      NotificationItem(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        subtitle: map['subtitle']?.toString() ?? '',
        time: map['time']?.toString() ?? '',
        type: _parseType(map['type']?.toString()),
        isRead: map['isRead'] == true,
      );
}
