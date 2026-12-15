import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_routes.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../navigation/screens/main_navigation.dart';
import '../services/auth_service.dart';
import '../widgets/auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _navigatedAfterAuth = false;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _authSub = AuthService.onAuthStateChange?.listen((data) async {
      if (data.event == AuthChangeEvent.signedIn &&
          data.session?.user != null &&
          !_navigatedAfterAuth &&
          !_isLoading) {
        _navigatedAfterAuth = true;
        await AuthService.syncCurrentUserProfile();
        AppNotifier.instance.notifyUserChanged();
        if (!mounted) return;
        final isArabic = AppNotifier.instance.isArabic;
        _showSnackBar(
          isArabic
              ? 'تم تسجيل الدخول بحساب Google بنجاح!'
              : 'Signed in with Google successfully!',
          isError: false,
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigation()),
          (_) => false,
        );
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    AppSnackBar.show(context, message, isError: isError);
  }

  Future<void> _handleRegister() async {
    final isArabic = AppNotifier.instance.isArabic;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showSnackBar(isArabic ? 'يرجى ملء جميع الحقول المطلوبة' : 'Please fill all required fields');
      return;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      _showSnackBar(isArabic ? 'يرجى إدخال بريد إلكتروني صالح' : 'Please enter a valid email address');
      return;
    }

    if (password.length < 6) {
      _showSnackBar(isArabic ? 'كلمة المرور يجب ألا تقل عن 6 أحرف' : 'Password must be at least 6 characters');
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar(isArabic ? 'كلمتا المرور غير متطابقتين' : 'Passwords do not match');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await AuthService.signUpWithEmail(
        email: email,
        password: password,
        fullName: name,
      );

      if (!mounted) return;

      if (response.user != null) {
        if (response.session != null) {
          _navigatedAfterAuth = true;
          _showSnackBar(
            isArabic ? 'تم إنشاء الحساب وتسجيل الدخول بنجاح!' : 'Account created successfully!',
            isError: false,
          );
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const MainNavigation()),
            (route) => false,
          );
        } else {
          _showSuccessDialog();
        }
      }
    } catch (e) {
      _showSnackBar(AuthService.parseAuthError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    final isArabic = AppNotifier.instance.isArabic;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Directionality(
        textDirection: AppNotifier.instance.textDirection,
        child: AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border),
          ),
          title: Text(
            isArabic ? 'تم إنشاء الحساب بنجاح!' : 'Account Created Successfully!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            isArabic
                ? 'تم تسجيل حسابك في قاعدة البيانات! إذا كان تفعيل البريد مفعّلاً في Supabase، يرجى تأكيد الرابط في بريدك، ثم تسجيل الدخول.'
                : 'Your account has been registered in the database! Please check your email to confirm if verification is enabled, then sign in.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          actions: [
            Center(
              child: GradientButton(
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _goToLogin();
                },
                child: Text(
                  isArabic ? 'العودة لتسجيل الدخول' : 'Go to Sign In',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToLogin() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isGoogleLoading = true);
    try {
      final launched = await AuthService.signInWithGoogle();
      if (!mounted) return;
      if (!launched) {
        final isArabic = AppNotifier.instance.isArabic;
        _showSnackBar(
          isArabic
              ? 'تعذر فتح صفحة تسجيل الدخول بحساب Google'
              : 'Could not launch Google Sign-In',
        );
      }
    } catch (e) {
      _showSnackBar(AuthService.parseAuthError(e));
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppNotifier.instance,
      builder: (context, _) {
        final isArabic = AppNotifier.instance.isArabic;

        return Directionality(
          textDirection: AppNotifier.instance.textDirection,
          child: AuthScaffold(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 8),

                // Header with Logo
                AuthHeader(
                  subtitle: isArabic ? 'إنشاء حساب جديد' : 'Create a New Account',
                  logoSize: 80,
                ),

                const SizedBox(height: 28),

                // Full Name Field
                AuthTextField(
                  controller: _nameController,
                  hintText: isArabic ? 'الاسم الكامل' : 'Full Name',
                  suffixIcon: Icons.person_outline_rounded,
                ),

                const SizedBox(height: 14),

                // Email Field
                AuthTextField(
                  controller: _emailController,
                  hintText: isArabic ? 'البريد الإلكتروني' : 'Email Address',
                  suffixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 14),

                // Password Field
                AuthTextField(
                  controller: _passwordController,
                  hintText: isArabic ? 'كلمة المرور (6 أحرف أو أكثر)' : 'Password (6+ characters)',
                  suffixIcon: Icons.lock_outline_rounded,
                  isPassword: true,
                  obscureText: _obscurePassword,
                  onToggleVisibility: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),

                const SizedBox(height: 14),

                // Confirm Password Field
                AuthTextField(
                  controller: _confirmPasswordController,
                  hintText: isArabic ? 'تأكيد كلمة المرور' : 'Confirm Password',
                  suffixIcon: Icons.lock_clock_outlined,
                  isPassword: true,
                  obscureText: _obscureConfirmPassword,
                  onToggleVisibility: () {
                    setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                  },
                ),

                const SizedBox(height: 24),

                // Sign Up Button
                AuthButton(
                  text: isArabic ? 'إنشاء الحساب' : 'Create Account',
                  onTap: _handleRegister,
                  isLoading: _isLoading,
                ),

                const SizedBox(height: 22),

                // "أو" Divider
                const OrDivider(),

                const SizedBox(height: 20),

                // Google Auth Button
                SocialAuthButtons(
                  onGoogleTap: _handleGoogleSignIn,
                  isLoading: _isGoogleLoading,
                ),

                const SizedBox(height: 24),

                // Return to Login: "لديك حساب بالفعل؟ تسجيل الدخول"
                AuthSwitchPrompt(
                  promptText: isArabic ? 'لديك حساب بالفعل؟ ' : 'Already have an account? ',
                  actionText: isArabic ? 'تسجيل الدخول' : 'Sign In',
                  onTap: _goToLogin,
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}
