import 'package:flutter/material.dart';
import '../models/notification_item.dart';

class NotificationService extends ChangeNotifier {
  static final NotificationService instance = NotificationService._internal();

  NotificationService._internal() {
    _initDefaultNotifications();
  }

  final List<NotificationItem> _items = [];

  List<NotificationItem> get items => List.unmodifiable(_items);

  int get unreadCount => _items.where((i) => !i.isRead).length;

  void _initDefaultNotifications() {
    _items.clear();
    _items.addAll([
      NotificationItem(
        id: '1',
        title: 'جلسة مباشرة بعد ساعتين',
        subtitle: 'Clean Architecture مع أحمد السيد الساعة 8:00 م',
        time: 'قبل 5 د',
        type: NotificationType.live,
        isRead: false,
      ),
      NotificationItem(
        id: '2',
        title: 'حصلت على شارة جديدة',
        subtitle: 'أكملت 7 أيام تعلم متتالية، استمر!',
        time: 'قبل ساعة',
        type: NotificationType.badge,
        isRead: false,
      ),
      NotificationItem(
        id: '3',
        title: 'شهادتك جاهزة',
        subtitle: 'يمكنك الآن تحميل شهادة JavaScript المتقدم',
        time: 'قبل 3 ساعات',
        type: NotificationType.certificate,
        isRead: false,
      ),
      NotificationItem(
        id: '4',
        title: 'كورس جديد يناسبك',
        subtitle: 'مدخل إلى الذكاء الاصطناعي بدأ اليوم',
        time: 'أمس',
        type: NotificationType.course,
        isRead: true,
      ),
      NotificationItem(
        id: '5',
        title: 'تذكير الدراسة اليومي',
        subtitle: 'خصص 20 دقيقة لإكمال درسك التالي',
        time: 'أمس',
        type: NotificationType.reminder,
        isRead: true,
      ),
    ]);
  }

  void markAllAsRead() {
    for (var item in _items) {
      item.isRead = true;
    }
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index != -1 && !_items[index].isRead) {
      _items[index].isRead = true;
      notifyListeners();
    }
  }

  void addNotification(NotificationItem item) {
    _items.insert(0, item);
    notifyListeners();
  }
}
