import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../auth/services/auth_service.dart';
import '../../auth/services/biometric_auth_service.dart';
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
  bool _biometricEnabled = false;
  bool _biometricSupported = false;

  String get _selectedLanguage => AppNotifier.instance.language;
  bool get _isArabic => AppNotifier.instance.isArabic;
  SettingsStrings get _s => SettingsStrings(isArabic: _isArabic);
  int _currentNavIndex = 4;

  @override
  void initState() {
    super.initState();
    _loadBiometricState();
  }

  Future<void> _loadBiometricState() async {
    final supported = await BiometricAuthService.isDeviceSupported();
    final enabled = supported ? await BiometricAuthService.isEnabled() : false;
    if (!mounted) return;
    setState(() {
      _biometricSupported = supported;
      _biometricEnabled = enabled;
    });
  }

  Future<void> _toggleBiometric(bool val) async {
    if (!val) {
      await BiometricAuthService.disableBiometric();
      if (!mounted) return;
      setState(() => _biometricEnabled = false);
      _showFeedback(
        _isArabic
            ? 'تم إيقاف الدخول بالبصمة / Face ID'
            : 'Biometric login disabled',
      );
      return;
    }

    if (!_biometricSupported) {
      _showFeedback(
        _isArabic
            ? 'جهازك لا يدعم البصمة أو Face ID'
            : 'Biometrics are not supported on this device',
      );
      return;
    }

    final email = AuthService.currentUser?.email;
    if (email == null || email.isEmpty) {
      _showFeedback(
        _isArabic
            ? 'يرجى تسجيل الدخول بالبريد الإلكتروني أولاً'
            : 'Please sign in with email first',
      );
      return;
    }

    final enteredPassword = await showDialog<String>(
      context: context,
      builder: (_) => _BiometricPasswordDialog(isArabic: _isArabic),
    );

    if (enteredPassword == null || enteredPassword.isEmpty) return;

    try {
      // Verify password against Supabase before saving
      await AuthService.signInWithEmail(
        email: email,
        password: enteredPassword,
      );
      final ok = await BiometricAuthService.enableBiometric(
        email: email,
        password: enteredPassword,
        isArabic: _isArabic,
      );
      if (!mounted) return;
      setState(() => _biometricEnabled = ok);
      _showFeedback(
        ok
            ? (_isArabic
                ? 'تم تفعيل الدخول بالبصمة / Face ID بنجاح!'
                : 'Biometric login enabled!')
            : (_isArabic
                ? 'تم إلغاء التحقق بالبصمة'
                : 'Biometric verification cancelled'),
      );
    } catch (e) {
      if (!mounted) return;
      _showFeedback(AuthService.parseAuthError(e));
    }
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDarkMode != null && widget.isDarkMode != _darkMode) {
      AppNotifier.instance.setDarkMode(widget.isDarkMode!);
    }
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    AppSnackBar.show(context, message, backgroundColor: AppColors.surface);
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
                            icon: Icons.fingerprint_rounded,
                            iconColor: AppColors.primaryLight,
                            title: _isArabic
                                ? 'الدخول بالبصمة / Face ID'
                                : 'Fingerprint / Face ID Login',
                            value: _biometricEnabled,
                            isDark: _darkMode,
                            onChanged: _toggleBiometric,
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

class _BiometricPasswordDialog extends StatefulWidget {
  final bool isArabic;

  const _BiometricPasswordDialog({required this.isArabic});

  @override
  State<_BiometricPasswordDialog> createState() =>
      _BiometricPasswordDialogState();
}

class _BiometricPasswordDialogState extends State<_BiometricPasswordDialog> {
  final TextEditingController _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = widget.isArabic;

    return Directionality(
      textDirection: AppNotifier.instance.textDirection,
      child: AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(
          isArabic
              ? 'تفعيل الدخول بالبصمة / Face ID'
              : 'Enable Fingerprint / Face ID',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isArabic
                  ? 'أدخل كلمة المرور لتأكيد هويتك وحفظها مشفّرة للدخول بالبصمة:'
                  : 'Enter your password once to securely save it for biometric login:',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: _obscure,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: isArabic ? 'كلمة المرور' : 'Password',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              isArabic ? 'إلغاء' : 'Cancel',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          GradientButton(
            borderRadius: 10,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            onPressed: () =>
                Navigator.pop(context, _passwordController.text.trim()),
            child: Text(
              isArabic ? 'تأكيد' : 'Confirm',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
