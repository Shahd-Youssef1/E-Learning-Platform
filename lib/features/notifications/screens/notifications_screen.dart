import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_routes.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../navigation/widgets/bottom_nav_bar.dart';
import '../models/notification_item.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    NotificationService.instance.loadNotifications(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final notifier = AppNotifier.instance;

    return AnimatedBuilder(
      animation: Listenable.merge([notifier, NotificationService.instance]),
      builder: (context, _) {
        final isArabic = notifier.isArabic;
        final service = NotificationService.instance;
        final items = service.items;
        final unreadCount = service.unreadCount;

        return Directionality(
          textDirection: notifier.textDirection,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            extendBody: true,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  // App Bar Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Leading Action Button: Mark all as read
                        _buildCircleButton(
                          icon: Icons.done_all_rounded,
                          tooltip: isArabic
                              ? 'تحديد الكل كمقروء'
                              : 'Mark all as read',
                          onTap: () {
                            service.markAllAsRead();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isArabic
                                      ? 'تم تحديد جميع الإشعارات كمقروءة'
                                      : 'All notifications marked as read',
                                  textAlign: TextAlign.center,
                                ),
                                duration: const Duration(seconds: 2),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          },
                        ),

                        // Center Title
                        Text(
                          isArabic ? 'الإشعارات' : 'Notifications',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        // Back Button
                        _buildCircleButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: isArabic ? 'رجوع' : 'Back',
                          onTap: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            } else {
                              Navigator.pushReplacementNamed(
                                context,
                                AppRoutes.home,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Subheader: "الأحدث" & Badge
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isArabic ? 'الأحدث' : 'Recent',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (unreadCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.primary.withValues(
                                  alpha: 0.45,
                                ),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              isArabic
                                  ? '$unreadCount جديد'
                                  : '$unreadCount new',
                              style: const TextStyle(
                                color: AppColors.primaryLight,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Notifications List
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.primaryLight,
                      backgroundColor: AppColors.surface,
                      onRefresh: () =>
                          service.loadNotifications(forceRefresh: true),
                      child: items.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.55,
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.notifications_none_rounded,
                                          size: 56,
                                          color: AppColors.textSecondary
                                              .withValues(alpha: 0.6),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          isArabic
                                              ? 'لا توجد إشعارات جديدة حالياً'
                                              : 'No new notifications yet',
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          isArabic
                                              ? 'ستظهر هنا أي تحديثات أو كورسات أو شهادات جديدة'
                                              : 'New courses, certificates, and updates will appear here',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsetsDirectional.fromSTEB(
                                20,
                                8,
                                20,
                                BottomNavBar.scrollBottomPadding(context),
                              ),
                              itemCount: items.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 14),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                return _buildNotificationCard(
                                  context,
                                  item: item,
                                  isArabic: isArabic,
                                  onTap: () => _handleItemTap(context, item),
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: BottomNavBar(
              currentIndex: 0,
              onTap: (index) {
                if (index == 0) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.home,
                    (route) => false,
                  );
                } else if (index == 1) {
                  Navigator.pushReplacementNamed(context, AppRoutes.courses);
                } else if (index == 2) {
                  Navigator.pushReplacementNamed(context, AppRoutes.progress);
                } else if (index == 3) {
                  Navigator.pushReplacementNamed(context, AppRoutes.quizzes);
                } else if (index == 4) {
                  Navigator.pushReplacementNamed(context, AppRoutes.profile);
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return AnimatedTapIcon(
      icon: icon,
      size: 20,
      tooltip: tooltip,
      useSurface: true,
      borderRadius: 22,
      onTap: onTap,
    );
  }

  Widget _buildNotificationCard(
    BuildContext context, {
    required NotificationItem item,
    required bool isArabic,
    required VoidCallback onTap,
  }) {
    final isUnread = !item.isRead;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      borderColor: isUnread ? AppColors.primaryLight : null,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.time,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Icon Box
          _buildTypeIcon(item.type),
        ],
      ),
    );
  }

  Widget _buildTypeIcon(NotificationType type) {
    final Color accentColor;
    final IconData iconData;
    switch (type) {
      case NotificationType.live:
        accentColor = AppColors.live;
        iconData = Icons.sensors_rounded;
        break;
      case NotificationType.badge:
        accentColor = AppColors.warning;
        iconData = Icons.emoji_events_rounded;
        break;
      case NotificationType.certificate:
        accentColor = AppColors.primaryLight;
        iconData = Icons.workspace_premium_rounded;
        break;
      case NotificationType.course:
        accentColor = AppColors.catDesign;
        iconData = Icons.lightbulb_rounded;
        break;
      case NotificationType.reminder:
        accentColor = AppColors.accent;
        iconData = Icons.alarm_rounded;
        break;
    }

    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Center(child: Icon(iconData, color: accentColor, size: 25)),
    );
  }

  void _handleItemTap(BuildContext context, NotificationItem item) {
    NotificationService.instance.markAsRead(item.id);

    switch (item.type) {
      case NotificationType.live:
        _showLiveSessionDialog(context, item);
        break;

      case NotificationType.badge:
        Navigator.pushNamed(context, AppRoutes.progress);
        break;

      case NotificationType.certificate:
        Navigator.pushNamed(context, AppRoutes.certificates);
        break;

      case NotificationType.course:
        Navigator.pushNamed(context, AppRoutes.courses);
        break;

      case NotificationType.reminder:
        Navigator.pushNamed(context, AppRoutes.lessonPlayer);
        break;
    }
  }

  void _showLiveSessionDialog(BuildContext context, NotificationItem item) {
    final isArabic = AppNotifier.instance.isArabic;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Directionality(
          textDirection: AppNotifier.instance.textDirection,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border(
                top: BorderSide(color: AppColors.borderStrong, width: 1.5),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x33EF4444),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.sensors_rounded,
                            color: AppColors.live,
                            size: 14,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'مباشر',
                            style: TextStyle(
                              color: AppColors.live,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: GradientButton(
                    height: 48,
                    borderRadius: 14,
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isArabic
                                ? 'تم تسجيل حضورك في الجلسة المباشرة بنجاح!'
                                : 'Successfully registered for the live session!',
                            textAlign: TextAlign.center,
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                    child: Center(
                      child: Text(
                        isArabic ? 'تسجيل الحضور الآن' : 'Register Attendance',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}
