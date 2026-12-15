import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/app_notifier.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../services/auth_service.dart';

class ForgotPasswordDialog extends StatefulWidget {
  final String initialEmail;
  final void Function(String message, {bool isError}) onNotify;

  const ForgotPasswordDialog({
    super.key,
    this.initialEmail = '',
    required this.onNotify,
  });

  static Future<void> show(
    BuildContext context, {
    String initialEmail = '',
    required void Function(String message, {bool isError}) onNotify,
  }) {
    return showDialog(
      context: context,
      builder: (_) => ForgotPasswordDialog(
        initialEmail: initialEmail,
        onNotify: onNotify,
      ),
    );
  }

  /// Shown automatically when the app opens via a Supabase password recovery deep link
  static Future<void> showNewPasswordDialog(
    BuildContext context, {
    required void Function(String message, {bool isError}) onNotify,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SetNewPasswordDialog(onNotify: onNotify),
    );
  }

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  late final TextEditingController _resetEmailController;
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isResetting = false;
  bool _emailSent = false;
  bool _obscureNew = true;

  @override
  void initState() {
    super.initState();
    _resetEmailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _resetEmailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSendResetLink() async {
    final isArabic = AppNotifier.instance.isArabic;
    final email = _resetEmailController.text.trim();
    if (email.isEmpty) {
      widget.onNotify(
        isArabic ? 'يرجى كتابة البريد الإلكتروني' : 'Please enter your email',
        isError: true,
      );
      return;
    }

    setState(() => _isResetting = true);
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb ? null : 'io.supabase.eduflow://login-callback/',
      );
      if (!mounted) return;
      setState(() => _emailSent = true);
      widget.onNotify(
        isArabic
            ? 'تم إرسال رسالة الاستعادة إلى $email'
            : 'Recovery email sent to $email',
        isError: false,
      );
    } on AuthException catch (e) {
      widget.onNotify(AuthService.parseAuthError(e), isError: true);
    } catch (e) {
      widget.onNotify(AuthService.parseAuthError(e), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isResetting = false);
      }
    }
  }

  Future<void> _handleVerifyOtpAndUpdatePassword() async {
    final isArabic = AppNotifier.instance.isArabic;
    final email = _resetEmailController.text.trim();
    final otp = _otpController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (otp.length < 6) {
      widget.onNotify(
        isArabic
            ? 'يرجى إدخال كود التحقق المكون من 6 أرقام'
            : 'Please enter the 6-digit verification code',
        isError: true,
      );
      return;
    }

    if (newPassword.length < 6) {
      widget.onNotify(
        isArabic
            ? 'كلمة المرور يجب ألا تقل عن 6 أحرف'
            : 'Password must be at least 6 characters',
        isError: true,
      );
      return;
    }

    if (newPassword != confirmPassword) {
      widget.onNotify(
        isArabic ? 'كلمتا المرور غير متطابقتين' : 'Passwords do not match',
        isError: true,
      );
      return;
    }

    setState(() => _isResetting = true);
    try {
      await Supabase.instance.client.auth.verifyOTP(
        email: email,
        token: otp,
        type: OtpType.recovery,
      );
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onNotify(
        isArabic
            ? 'تم تغيير كلمة المرور بنجاح! يمكنك تسجيل الدخول الآن.'
            : 'Password updated successfully! You can sign in now.',
        isError: false,
      );
    } catch (e) {
      widget.onNotify(AuthService.parseAuthError(e), isError: true);
    } finally {
      if (mounted) setState(() => _isResetting = false);
    }
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffix,
  }) {
    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: 14,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        textAlign: TextAlign.start,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        cursorColor: AppColors.primaryLight,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13.5,
          ),
          border: InputBorder.none,
          prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
          suffixIcon: suffix,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = AppNotifier.instance.isArabic;

    return Directionality(
      textDirection: AppNotifier.instance.textDirection,
      child: AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(
          _emailSent
              ? (isArabic ? 'تعيين كلمة مرور جديدة' : 'Set New Password')
              : (isArabic ? 'استعادة كلمة المرور' : 'Reset Password'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_emailSent) ...[
                Text(
                  isArabic
                      ? 'أدخل بريدك الإلكتروني المسجل وسنرسل لك كود أو رابط لإعادة تعيين كلمة المرور.'
                      : 'Enter your registered email and we will send you a code or link to reset your password.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                _buildInput(
                  controller: _resetEmailController,
                  hint: 'name@example.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
              ] else ...[
                Text(
                  isArabic
                      ? 'افتح الرابط المرسل على الموبايل، أو أدخل كود التحقق المكون من 6 أرقام وكلمة المرور الجديدة هنا:'
                      : 'Open the reset link on your phone, or enter the 6-digit code and your new password below:',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                _buildInput(
                  controller: _otpController,
                  hint: isArabic ? 'كود التحقق (6 أرقام)' : '6-digit code',
                  icon: Icons.pin_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                _buildInput(
                  controller: _newPasswordController,
                  hint: isArabic ? 'كلمة المرور الجديدة' : 'New Password',
                  icon: Icons.lock_outline_rounded,
                  obscureText: _obscureNew,
                  suffix: IconButton(
                    icon: Icon(
                      _obscureNew
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                ),
                const SizedBox(height: 10),
                _buildInput(
                  controller: _confirmPasswordController,
                  hint: isArabic
                      ? 'تأكيد كلمة المرور الجديدة'
                      : 'Confirm New Password',
                  icon: Icons.lock_clock_outlined,
                  obscureText: _obscureNew,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              isArabic ? 'إغلاق' : 'Close',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          GradientButton(
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            onPressed: _isResetting
                ? null
                : (_emailSent
                    ? _handleVerifyOtpAndUpdatePassword
                    : _handleSendResetLink),
            child: _isResetting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    _emailSent
                        ? (isArabic ? 'تحديث كلمة المرور' : 'Update Password')
                        : (isArabic ? 'إرسال' : 'Send'),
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

class _SetNewPasswordDialog extends StatefulWidget {
  final void Function(String message, {bool isError}) onNotify;

  const _SetNewPasswordDialog({required this.onNotify});

  @override
  State<_SetNewPasswordDialog> createState() => _SetNewPasswordDialogState();
}

class _SetNewPasswordDialogState extends State<_SetNewPasswordDialog> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isSaving = false;
  bool _obscure = true;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final isArabic = AppNotifier.instance.isArabic;
    final password = _newPasswordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();

    if (password.length < 6) {
      widget.onNotify(
        isArabic
            ? 'كلمة المرور يجب ألا تقل عن 6 أحرف'
            : 'Password must be at least 6 characters',
        isError: true,
      );
      return;
    }

    if (password != confirm) {
      widget.onNotify(
        isArabic ? 'كلمتا المرور غير متطابقتين' : 'Passwords do not match',
        isError: true,
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: password),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onNotify(
        isArabic
            ? 'تم تعيين كلمة المرور الجديدة بنجاح!'
            : 'New password set successfully!',
        isError: false,
      );
    } catch (e) {
      widget.onNotify(AuthService.parseAuthError(e), isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = AppNotifier.instance.isArabic;

    return Directionality(
      textDirection: AppNotifier.instance.textDirection,
      child: AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(
          isArabic ? 'تعيين كلمة مرور جديدة' : 'Set New Password',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassCard(
              padding: EdgeInsets.zero,
              borderRadius: 14,
              child: TextField(
                controller: _newPasswordController,
                obscureText: _obscure,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  hintText: isArabic ? 'كلمة المرور الجديدة' : 'New Password',
                  hintStyle: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13.5,
                  ),
                  border: InputBorder.none,
                  prefixIcon: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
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
            ),
            const SizedBox(height: 12),
            GlassCard(
              padding: EdgeInsets.zero,
              borderRadius: 14,
              child: TextField(
                controller: _confirmPasswordController,
                obscureText: _obscure,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  hintText: isArabic
                      ? 'تأكيد كلمة المرور الجديدة'
                      : 'Confirm New Password',
                  hintStyle: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13.5,
                  ),
                  border: InputBorder.none,
                  prefixIcon: const Icon(
                    Icons.lock_clock_outlined,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              isArabic ? 'إلغاء' : 'Cancel',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          GradientButton(
            borderRadius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            onPressed: _isSaving ? null : _handleSave,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    isArabic ? 'حفظ' : 'Save',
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
