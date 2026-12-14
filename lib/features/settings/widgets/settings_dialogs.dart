import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_routes.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../auth/services/auth_service.dart';
import 'settings_strings.dart';

class SettingsDialogs {
  /// Base bottom sheet style supporting dark-purple glass theme and RTL/LTR
  static Future<T?> _showSheet<T>({
    required BuildContext context,
    required Widget child,
    bool isDark = true,
    bool isArabic = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(color: AppColors.border, width: 1.5),
            ),
          ),
          padding: EdgeInsetsDirectional.only(
            start: 20,
            end: 20,
            top: 12,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }

  /// 1. Language Selection Sheet (Arabic & English only)
  static Future<String?> showLanguageSheet(
    BuildContext context, {
    required String currentLanguage,
    bool isDark = true,
    bool isArabic = true,
  }) {
    final s = SettingsStrings(isArabic: isArabic);
    final languages = [
      ('العربية', isArabic ? 'العربية (الافتراضية)' : 'Arabic (Default)'),
      ('English', isArabic ? 'الإنجليزية' : 'English'),
    ];

    return _showSheet<String>(
      context: context,
      isDark: isDark,
      isArabic: isArabic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetTitle(s.chooseLanguage, isDark),
          const SizedBox(height: 16),
          ...languages.map((lang) {
            final isSelected = lang.$1 == currentLanguage;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                padding: EdgeInsets.zero,
                borderRadius: 14,
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.16)
                    : null,
                borderColor: isSelected ? AppColors.primary : null,
                onTap: () => Navigator.pop(context, lang.$1),
                child: ListTile(
                  title: Text(
                    lang.$1,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.primaryLight
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    lang.$2,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  leading: Icon(
                    Icons.language_rounded,
                    color: isSelected
                        ? AppColors.primaryLight
                        : AppColors.textSecondary,
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primaryLight,
                        )
                      : null,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// 2. Edit Profile Sheet (Connected to Supabase)
  static Future<void> showEditProfileSheet(
    BuildContext context, {
    bool isDark = true,
    bool isArabic = true,
  }) {
    return _showSheet(
      context: context,
      isDark: isDark,
      isArabic: isArabic,
      child: _EditProfileSheetContent(
        parentContext: context,
        isDark: isDark,
        isArabic: isArabic,
      ),
    );
  }

  /// 3. Privacy & Security Sheet (Connected to Supabase)
  static Future<void> showPrivacySheet(
    BuildContext context, {
    bool isDark = true,
    bool isArabic = true,
  }) {
    final s = SettingsStrings(isArabic: isArabic);
    final userEmail = AuthService.currentUser?.email;

    return _showSheet(
      context: context,
      isDark: isDark,
      isArabic: isArabic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetTitle(s.privacySecurity, isDark),
          if (userEmail != null && userEmail.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              userEmail,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
              ),
            ),
          ],
          const SizedBox(height: 18),
          _cardTile(
            icon: Icons.key_rounded,
            iconColor: AppColors.info,
            title: s.changePassword,
            subtitle: s.passwordSubtitle,
            isDark: isDark,
            isArabic: isArabic,
            onTap: () {
              Navigator.pop(context);
              _showChangePasswordSheet(
                context,
                isDark: isDark,
                isArabic: isArabic,
              );
            },
          ),
          const SizedBox(height: 12),
          _cardTile(
            icon: Icons.delete_forever_rounded,
            iconColor: AppColors.danger,
            textColor: AppColors.danger,
            title: s.deleteAccount,
            subtitle: isArabic
                ? 'حذف كافة بيانات الحساب من Supabase نهائياً'
                : 'Permanently remove all your account data from Supabase',
            isDark: isDark,
            isArabic: isArabic,
            onTap: () {
              Navigator.pop(context);
              _confirmDelete(context, isDark: isDark, isArabic: isArabic);
            },
          ),
        ],
      ),
    );
  }

  static Future<void> _showChangePasswordSheet(
    BuildContext context, {
    required bool isDark,
    required bool isArabic,
  }) {
    return _showSheet(
      context: context,
      isDark: isDark,
      isArabic: isArabic,
      child: _ChangePasswordSheetContent(
        parentContext: context,
        isDark: isDark,
        isArabic: isArabic,
      ),
    );
  }

  /// 4. Help Center Sheet
  static Future<void> showHelpCenterSheet(
    BuildContext context, {
    bool isDark = true,
    bool isArabic = true,
  }) {
    final s = SettingsStrings(isArabic: isArabic);

    return _showSheet(
      context: context,
      isDark: isDark,
      isArabic: isArabic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetTitle(s.helpCenterTitle, isDark),
          const SizedBox(height: 14),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            borderRadius: 12,
            child: TextField(
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: s.searchFaq,
                hintStyle: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
                icon: const Icon(Icons.search, color: AppColors.textSecondary),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _faqTile(s.faq1Q, s.faq1A, isDark),
          _faqTile(s.faq2Q, s.faq2A, isDark),
          _faqTile(s.faq3Q, s.faq3A, isDark),
        ],
      ),
    );
  }

  /// 6. Contact Us Sheet
  static Future<void> showContactSheet(
    BuildContext context, {
    bool isDark = true,
    bool isArabic = true,
  }) {
    final s = SettingsStrings(isArabic: isArabic);

    return _showSheet(
      context: context,
      isDark: isDark,
      isArabic: isArabic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sheetTitle(s.contactUsTitle, isDark),
          const SizedBox(height: 10),
          Text(
            s.contactUsSubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          _cardTile(
            icon: Icons.chat_bubble_rounded,
            iconColor: AppColors.info,
            title: s.liveChat,
            isDark: isDark,
            isArabic: isArabic,
            onTap: () {
              Navigator.pop(context);
              _showToast(context, s.liveChatConnecting, isDark: isDark);
            },
          ),
          const SizedBox(height: 10),
          _cardTile(
            icon: Icons.email_rounded,
            iconColor: AppColors.warning,
            title: s.emailSupport,
            isDark: isDark,
            isArabic: isArabic,
            onTap: () {
              Navigator.pop(context);
              _showToast(context, s.emailCopied, isDark: isDark);
            },
          ),
          const SizedBox(height: 10),
          _cardTile(
            icon: Icons.phone_in_talk_rounded,
            iconColor: AppColors.success,
            title: s.whatsappSupport,
            isDark: isDark,
            isArabic: isArabic,
            onTap: () {
              Navigator.pop(context);
              _showToast(context, s.openingWhatsapp, isDark: isDark);
            },
          ),
        ],
      ),
    );
  }

  /// 7. Interactive Rate App Dialog
  static Future<void> showRateAppDialog(
    BuildContext context, {
    bool isDark = true,
    bool isArabic = true,
  }) {
    final s = SettingsStrings(isArabic: isArabic);
    int rating = 5;
    final feedbackCtrl = TextEditingController();

    return showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return Directionality(
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            child: AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: AppColors.border),
              ),
              title: Column(
                children: [
                  Text(
                    s.rateAppTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.rateAppSubtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final star = i + 1;
                      return AnimatedTapIcon(
                        icon: star <= rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 32,
                        color: star <= rating
                            ? const Color(0xFFFBBF24)
                            : Colors.white70,
                        onTap: () => setDialogState(() => rating = star),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.sentimentText(rating),
                    style: const TextStyle(
                      color: AppColors.primaryLight,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 2,
                    ),
                    borderRadius: 12,
                    child: TextField(
                      controller: feedbackCtrl,
                      maxLines: 3,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        hintText: s.feedbackHint,
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
              actionsPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: Text(
                    s.later,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                GradientButton(
                  borderRadius: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  onPressed: () {
                    Navigator.pop(dialogCtx);
                    _showToast(
                      context,
                      s.ratingSubmitted(rating),
                      isDark: isDark,
                    );
                  },
                  child: Text(
                    s.submitRating,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- Reusable UI Helpers ---

  static Widget _sheetTitle(String text, bool isDark) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(
      color: AppColors.textPrimary,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
  );

  static Widget _primaryButton({
    required String text,
    required VoidCallback? onPressed,
    bool isLoading = false,
  }) => GradientButton(
    onPressed: isLoading ? null : onPressed,
    height: 50,
    borderRadius: 14,
    child: Center(
      child: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.2,
              ),
            )
          : Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
    ),
  );

  static Widget _textField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    required bool isDark,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    bool enabled = true,
  }) => GlassCard(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    borderRadius: 14,
    child: TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      enabled: enabled,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        filled: false,
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
        ),
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
        icon: Icon(icon, color: AppColors.textSecondary, size: 20),
        suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        suffixIcon: suffixIcon,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
    ),
  );

  static Widget _errorBanner(String message) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.danger.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.danger.withValues(alpha: 0.5)),
    ),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: AppColors.danger,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  static Widget _cardTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    Color? textColor,
    required bool isDark,
    required bool isArabic,
    required VoidCallback onTap,
  }) => GlassCard(
    padding: EdgeInsets.zero,
    borderRadius: 14,
    onTap: onTap,
    child: ListTile(
      leading: Icon(icon, color: iconColor, size: 22),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            )
          : null,
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        color: AppColors.textSecondary,
        size: 15,
      ),
    ),
  );

  static Widget _faqTile(String question, String answer, bool isDark) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: GlassCard(
          padding: EdgeInsets.zero,
          borderRadius: 14,
          child: ExpansionTile(
            title: Text(
              question,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
            iconColor: AppColors.primaryLight,
            collapsedIconColor: AppColors.textSecondary,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
                child: Text(
                  answer,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  static void _confirmDelete(
    BuildContext context, {
    required bool isDark,
    required bool isArabic,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DeleteAccountDialog(
        parentContext: context,
        isDark: isDark,
        isArabic: isArabic,
      ),
    );
  }

  static void _showToast(
    BuildContext context,
    String message, {
    bool isDark = true,
    Color? color,
  }) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: color ?? AppColors.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }
}

class _EditProfileSheetContent extends StatefulWidget {
  final BuildContext parentContext;
  final bool isDark;
  final bool isArabic;

  const _EditProfileSheetContent({
    required this.parentContext,
    required this.isDark,
    required this.isArabic,
  });

  @override
  State<_EditProfileSheetContent> createState() =>
      _EditProfileSheetContentState();
}

class _EditProfileSheetContentState extends State<_EditProfileSheetContent> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _isLoadingInitial = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCurrentProfile();
  }

  Future<void> _loadCurrentProfile() async {
    final user = AuthService.currentUser;
    if (user != null) {
      final meta = user.userMetadata;
      _nameCtrl.text = (meta?['full_name'] ?? meta?['name'] ?? '')
          .toString()
          .trim();
      _emailCtrl.text = (user.email ?? '').trim();
    }

    final profile = await AuthService.getProfileData();
    if (!mounted) return;
    setState(() {
      if (_nameCtrl.text.trim().isEmpty && profile.fullName.isNotEmpty) {
        _nameCtrl.text = profile.fullName;
      }
      if (_emailCtrl.text.trim().isEmpty && profile.email.isNotEmpty) {
        _emailCtrl.text = profile.email;
      }
      _isLoadingInitial = false;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final s = SettingsStrings(isArabic: widget.isArabic);
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();

    if (AuthService.currentUser == null) {
      setState(() => _errorMessage = s.notSignedInError);
      return;
    }
    if (name.isEmpty) {
      setState(() => _errorMessage = s.enterValidName);
      return;
    }
    if (!RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$').hasMatch(email)) {
      setState(() => _errorMessage = s.enterValidEmail);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final emailPending = await AuthService.updateProfile(
        fullName: name,
        email: email,
      );
      if (!mounted) return;
      Navigator.pop(context);
      if (widget.parentContext.mounted) {
        SettingsDialogs._showToast(
          widget.parentContext,
          emailPending ? s.emailConfirmationSent : s.changesSaved,
          isDark: widget.isDark,
          color: AppColors.success,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = AuthService.parseAuthError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = SettingsStrings(isArabic: widget.isArabic);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsDialogs._sheetTitle(s.editProfile, widget.isDark),
        const SizedBox(height: 18),
        if (_errorMessage != null) SettingsDialogs._errorBanner(_errorMessage!),
        if (_isLoadingInitial)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primaryLight),
            ),
          )
        else ...[
          SettingsDialogs._textField(
            label: s.fullName,
            hint: widget.isArabic ? 'أدخل اسمك الكامل' : 'Enter your full name',
            controller: _nameCtrl,
            icon: Icons.person_outline_rounded,
            isDark: widget.isDark,
            enabled: !_isSaving,
          ),
          const SizedBox(height: 14),
          SettingsDialogs._textField(
            label: s.emailAddress,
            hint: widget.isArabic
                ? 'أدخل بريدك الإلكتروني'
                : 'Enter your email',
            controller: _emailCtrl,
            icon: Icons.email_outlined,
            isDark: widget.isDark,
            keyboardType: TextInputType.emailAddress,
            enabled: !_isSaving,
          ),
          const SizedBox(height: 22),
          SettingsDialogs._primaryButton(
            text: s.saveChanges,
            isLoading: _isSaving,
            onPressed: _handleSave,
          ),
        ],
      ],
    );
  }
}

class _ChangePasswordSheetContent extends StatefulWidget {
  final BuildContext parentContext;
  final bool isDark;
  final bool isArabic;

  const _ChangePasswordSheetContent({
    required this.parentContext,
    required this.isDark,
    required this.isArabic,
  });

  @override
  State<_ChangePasswordSheetContent> createState() =>
      _ChangePasswordSheetContentState();
}

class _ChangePasswordSheetContentState
    extends State<_ChangePasswordSheetContent> {
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isUpdating = false;
  bool _isSendingReset = false;
  String? _errorMessage;

  @override
  void dispose() {
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleUpdatePassword() async {
    final s = SettingsStrings(isArabic: widget.isArabic);
    final newPass = _newPassCtrl.text.trim();
    final confirmPass = _confirmPassCtrl.text.trim();

    if (AuthService.currentUser == null) {
      setState(() => _errorMessage = s.notSignedInError);
      return;
    }
    if (newPass.length < 6) {
      setState(() => _errorMessage = s.passwordTooShort);
      return;
    }
    if (newPass != confirmPass) {
      setState(() => _errorMessage = s.passwordsDoNotMatch);
      return;
    }

    setState(() {
      _isUpdating = true;
      _errorMessage = null;
    });

    try {
      await AuthService.changePassword(newPassword: newPass);
      if (!mounted) return;
      Navigator.pop(context);
      if (widget.parentContext.mounted) {
        SettingsDialogs._showToast(
          widget.parentContext,
          s.passwordUpdatedSuccess,
          isDark: widget.isDark,
          color: AppColors.success,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isUpdating = false;
        _errorMessage = AuthService.parseAuthError(e);
      });
    }
  }

  Future<void> _handleSendResetLink() async {
    final s = SettingsStrings(isArabic: widget.isArabic);
    final email = AuthService.currentUser?.email?.trim() ?? '';
    if (email.isEmpty) {
      setState(() => _errorMessage = s.notSignedInError);
      return;
    }

    setState(() {
      _isSendingReset = true;
      _errorMessage = null;
    });

    try {
      await AuthService.resetPassword(email);
      if (!mounted) return;
      Navigator.pop(context);
      if (widget.parentContext.mounted) {
        SettingsDialogs._showToast(
          widget.parentContext,
          s.passwordResetSent,
          isDark: widget.isDark,
          color: AppColors.success,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSendingReset = false;
        _errorMessage = AuthService.parseAuthError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = SettingsStrings(isArabic: widget.isArabic);
    final busy = _isUpdating || _isSendingReset;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsDialogs._sheetTitle(s.changePassword, widget.isDark),
        const SizedBox(height: 18),
        if (_errorMessage != null) SettingsDialogs._errorBanner(_errorMessage!),
        SettingsDialogs._textField(
          label: s.newPassword,
          hint: '••••••••',
          controller: _newPassCtrl,
          icon: Icons.lock_outline_rounded,
          isDark: widget.isDark,
          obscureText: _obscureNew,
          enabled: !busy,
          suffixIcon: AnimatedTapIcon(
            icon: _obscureNew
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded,
            size: 20,
            onTap: () => setState(() => _obscureNew = !_obscureNew),
          ),
        ),
        const SizedBox(height: 14),
        SettingsDialogs._textField(
          label: s.confirmNewPassword,
          hint: '••••••••',
          controller: _confirmPassCtrl,
          icon: Icons.lock_reset_rounded,
          isDark: widget.isDark,
          obscureText: _obscureConfirm,
          enabled: !busy,
          suffixIcon: AnimatedTapIcon(
            icon: _obscureConfirm
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded,
            size: 20,
            onTap: () => setState(() => _obscureConfirm = !_obscureConfirm),
          ),
        ),
        const SizedBox(height: 22),
        SettingsDialogs._primaryButton(
          text: s.updatePasswordBtn,
          isLoading: _isUpdating,
          onPressed: busy ? null : _handleUpdatePassword,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: busy ? null : _handleSendResetLink,
          child: _isSendingReset
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    color: AppColors.primaryLight,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  s.sendResetLinkInstead,
                  style: const TextStyle(
                    color: AppColors.primaryLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ],
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  final BuildContext parentContext;
  final bool isDark;
  final bool isArabic;

  const _DeleteAccountDialog({
    required this.parentContext,
    required this.isDark,
    required this.isArabic,
  });

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  bool _isDeleting = false;
  String? _errorMessage;

  Future<void> _handleDelete() async {
    final s = SettingsStrings(isArabic: widget.isArabic);
    if (AuthService.currentUser == null) {
      setState(() => _errorMessage = s.notSignedInError);
      return;
    }

    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      await AuthService.deleteAccount();
      if (!mounted) return;
      Navigator.pop(context);
      if (widget.parentContext.mounted) {
        SettingsDialogs._showToast(
          widget.parentContext,
          s.accountDeletedSuccess,
          isDark: widget.isDark,
        );
        Navigator.of(
          widget.parentContext,
          rootNavigator: true,
        ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorMessage = AuthService.parseAuthError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = SettingsStrings(isArabic: widget.isArabic);

    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.danger),
        ),
        title: Text(
          s.deleteAccountConfirmTitle,
          style: const TextStyle(
            color: AppColors.danger,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errorMessage != null)
              SettingsDialogs._errorBanner(_errorMessage!),
            Text(
              s.deleteAccountConfirmMessage,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _isDeleting ? null : () => Navigator.pop(context),
            child: Text(
              s.cancel,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
          ElevatedButton(
            onPressed: _isDeleting ? null : _handleDelete,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: _isDeleting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    s.yesDelete,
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
