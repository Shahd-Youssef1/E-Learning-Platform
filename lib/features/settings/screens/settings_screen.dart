import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../navigation/widgets/bottom_nav_bar.dart';
import '../widgets/settings_widgets.dart';

class SettingsScreen extends StatefulWidget {
  final bool? isDarkMode;
  final ValueChanged<bool>? onThemeChanged;
  final bool showBottomBar;

  const SettingsScreen({
    super.key,
    this.isDarkMode,
    this.onThemeChanged,
    this.showBottomBar = true,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool get _darkMode => AppNotifier.instance.isDark;
  bool _appNotifications = true;
  bool _dailyStudyReminder = true;
  bool _wifiOnlyDownload = false;

  String get _selectedLanguage => AppNotifier.instance.language;
  bool get _isArabic => AppNotifier.instance.isArabic;
  SettingsStrings get _s => SettingsStrings(isArabic: _isArabic);
  int _currentNavIndex = 4;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDarkMode != null && widget.isDarkMode != _darkMode) {
      AppNotifier.instance.setDarkMode(widget.isDarkMode!);
    }
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: widget.showBottomBar,
        bottomNavigationBar: widget.showBottomBar
            ? SettingsBottomBar(
                currentIndex: _currentNavIndex,
                isDark: _darkMode,
                isArabic: _isArabic,
                onTap: (index) {
                  setState(() => _currentNavIndex = index);
                  if (index != 4) {
                    final labels = _isArabic
                        ? [
                            'الرئيسية',
                            'الكورسات',
                            'تقدمي',
                            'الاختبارات',
                            'حسابي',
                          ]
                        : ['Home', 'Courses', 'Progress', 'Quizzes', 'Profile'];
                    _showFeedback(
                      _isArabic
                          ? 'الانتقال إلى: ${labels[index]}'
                          : 'Go to: ${labels[index]}',
                    );
                  }
                },
              )
            : null,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsetsDirectional.fromSTEB(
                    16,
                    8,
                    16,
                    widget.showBottomBar
                        ? BottomNavBar.scrollBottomPadding(context)
                        : 24,
                  ),
                  child: Column(
                    children: [
                      // Section 1: Preferences / التفضيلات
                      SettingsSection(
                        title: _s.preferences,
                        isDark: _darkMode,
                        children: [
                          SettingsSwitchTile(
                            icon: Icons.nightlight_round,
                            iconColor: AppColors.warning,
                            title: _s.darkMode,
                            value: _darkMode,
                            isDark: _darkMode,
                            onChanged: (val) {
                              AppNotifier.instance.setDarkMode(val);
                              setState(() {});
                              widget.onThemeChanged?.call(val);
                              _showFeedback(
                                val ? _s.darkModeOn : _s.darkModeOff,
                              );
                            },
                          ),
                          SettingsSwitchTile(
                            icon: Icons.notifications_rounded,
                            iconColor: AppColors.warning,
                            title: _s.notifications,
                            value: _appNotifications,
                            isDark: _darkMode,
                            onChanged: (val) {
                              setState(() => _appNotifications = val);
                              _showFeedback(
                                val ? _s.notificationsOn : _s.notificationsOff,
                              );
                            },
                          ),
                          SettingsSwitchTile(
                            icon: Icons.alarm_rounded,
                            iconColor: AppColors.danger,
                            title: _s.studyReminder,
                            value: _dailyStudyReminder,
                            isDark: _darkMode,
                            onChanged: (val) {
                              setState(() => _dailyStudyReminder = val);
                              _showFeedback(
                                val ? _s.reminderOn : _s.reminderOff,
                              );
                            },
                          ),
                          SettingsSwitchTile(
                            icon: Icons.signal_cellular_alt_rounded,
                            iconColor: AppColors.warning,
                            title: _s.wifiOnly,
                            value: _wifiOnlyDownload,
                            isDark: _darkMode,
                            onChanged: (val) {
                              setState(() => _wifiOnlyDownload = val);
                              _showFeedback(
                                val ? _s.wifiOnlyOn : _s.wifiOnlyOff,
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Section 2: Account / الحساب
                      SettingsSection(
                        title: _s.account,
                        isDark: _darkMode,
                        children: [
                          SettingsNavTile(
                            icon: Icons.language_rounded,
                            iconColor: AppColors.info,
                            title: _s.language,
                            isDark: _darkMode,
                            trailing: Text(
                              _selectedLanguage,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onTap: () async {
                              final chosenLang =
                                  await SettingsDialogs.showLanguageSheet(
                                    context,
                                    currentLanguage: _selectedLanguage,
                                    isDark: _darkMode,
                                    isArabic: _isArabic,
                                  );
                              if (chosenLang != null &&
                                  chosenLang != _selectedLanguage) {
                                AppNotifier.instance.setLanguage(chosenLang);
                                setState(() {});
                                _showFeedback(
                                  chosenLang == 'العربية'
                                      ? 'تم تحويل لغة التطبيق إلى العربية'
                                      : 'Language switched to English',
                                );
                              }
                            },
                          ),
                          SettingsNavTile(
                            icon: Icons.person_rounded,
                            iconColor: AppColors.info,
                            title: _s.editProfile,
                            isDark: _darkMode,
                            onTap: () => SettingsDialogs.showEditProfileSheet(
                              context,
                              isDark: _darkMode,
                              isArabic: _isArabic,
                            ),
                          ),
                          SettingsNavTile(
                            icon: Icons.lock_rounded,
                            iconColor: AppColors.warning,
                            title: _s.privacySecurity,
                            isDark: _darkMode,
                            onTap: () => SettingsDialogs.showPrivacySheet(
                              context,
                              isDark: _darkMode,
                              isArabic: _isArabic,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Section 3: Support / الدعم
                      SettingsSection(
                        title: _s.support,
                        isDark: _darkMode,
                        children: [
                          SettingsNavTile(
                            icon: Icons.help_rounded,
                            iconColor: AppColors.danger,
                            title: _s.helpCenter,
                            isDark: _darkMode,
                            onTap: () => SettingsDialogs.showHelpCenterSheet(
                              context,
                              isDark: _darkMode,
                              isArabic: _isArabic,
                            ),
                          ),
                          SettingsNavTile(
                            icon: Icons.chat_bubble_rounded,
                            iconColor: Colors.white,
                            title: _s.contactUs,
                            isDark: _darkMode,
                            onTap: () => SettingsDialogs.showContactSheet(
                              context,
                              isDark: _darkMode,
                              isArabic: _isArabic,
                            ),
                          ),
                          SettingsNavTile(
                            icon: Icons.star_rounded,
                            iconColor: AppColors.warning,
                            title: _s.rateApp,
                            isDark: _darkMode,
                            onTap: () => SettingsDialogs.showRateAppDialog(
                              context,
                              isDark: _darkMode,
                              isArabic: _isArabic,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Version info
                      const Text(
                        'EduFlow v2.4.0',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AnimatedTapIcon(
            icon: Icons.arrow_back_rounded,
            size: 20,
            useSurface: true,
            borderRadius: 22,
            onTap: () => Navigator.canPop(context)
                ? Navigator.pop(context)
                : _showFeedback(_s.rootScreenFeedback),
          ),
          Expanded(
            child: Text(
              _s.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 42, height: 42),
        ],
      ),
    );
  }
}
