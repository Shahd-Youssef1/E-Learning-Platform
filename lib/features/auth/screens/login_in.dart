import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_routes.dart';
import '../../../core/app_strings.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../navigation/screens/main_navigation.dart';
import '../services/auth_service.dart';
import '../services/biometric_auth_service.dart';
import '../widgets/auth_widgets.dart';

class LoginInScreen extends StatefulWidget {
  const LoginInScreen({super.key});

  @override
  State<LoginInScreen> createState() => _LoginInScreenState();
}

class _LoginInScreenState extends State<LoginInScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _isBiometricLoading = false;
  bool _biometricSupported = false;
  bool _biometricEnabled = false;
  bool _hasFaceId = false;
  bool _navigatedAfterAuth = false;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _loadBiometricStatus();
    _authSub = AuthService.onAuthStateChange?.listen((data) async {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        if (!mounted) return;
        await ForgotPasswordDialog.showNewPasswordDialog(
          context,
          onNotify: _showSnackBar,
        );
        return;
      }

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
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    AppSnackBar.show(context, message, isError: isError);
  }

  Future<void> _loadBiometricStatus() async {
    final supported = await BiometricAuthService.isDeviceSupported();
    final enabled = supported ? await BiometricAuthService.isEnabled() : false;
    final face = supported ? await BiometricAuthService.hasFaceId() : false;
    if (!mounted) return;
    setState(() {
      _biometricSupported = supported;
      _biometricEnabled = enabled;
      _hasFaceId = face;
    });
  }

  Future<void> _promptEnableBiometric({
    required String email,
    required String password,
  }) async {
    final isArabic = AppNotifier.instance.isArabic;
    final shouldEnable = await showDialog<bool>(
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
          icon: Icon(
            _hasFaceId ? Icons.face_rounded : Icons.fingerprint_rounded,
            color: AppColors.primaryLight,
            size: 46,
          ),
          title: Text(
            isArabic
                ? 'تفعيل الدخول بالبصمة / Face ID؟'
                : 'Enable Fingerprint / Face ID?',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            isArabic
                ? 'يمكنك تسجيل الدخول مستقبلاً ببصمة الإصبع أو الوجه بضغطة واحدة بدل كتابة البريد وكلمة المرور كل مرة.'
                : 'Sign in next time with a single tap using Fingerprint or Face ID instead of entering your email and password.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                isArabic ? 'لاحقاً' : 'Not now',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
            GradientButton(
              borderRadius: 12,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                isArabic ? 'تفعيل الآن' : 'Enable Now',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (shouldEnable == true) {
      final ok = await BiometricAuthService.enableBiometric(
        email: email,
        password: password,
        isArabic: isArabic,
      );
      if (mounted && ok) {
        _showSnackBar(
          isArabic
              ? 'تم تفعيل الدخول بالبصمة / Face ID بنجاح!'
              : 'Biometric login enabled successfully!',
          isError: false,
        );
      }
    }
  }

  Future<void> _handleBiometricLogin() async {
    final isArabic = AppNotifier.instance.isArabic;
    setState(() => _isBiometricLoading = true);

    try {
      final creds = await BiometricAuthService.authenticateAndGetCredentials(
        isArabic: isArabic,
      );
      if (!mounted) return;
      if (creds == null) return;

      final response = await AuthService.signInWithEmail(
        email: creds.email,
        password: creds.password,
      );
      if (!mounted) return;

      if (response.user != null) {
        _navigatedAfterAuth = true;
        _showSnackBar(
          isArabic ? 'تم تسجيل الدخول بنجاح!' : 'Signed in successfully!',
          isError: false,
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigation()),
        );
      }
    } catch (e) {
      _showSnackBar(AuthService.parseAuthError(e));
    } finally {
      if (mounted) setState(() => _isBiometricLoading = false);
    }
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar('يرجى إدخال البريد الإلكتروني وكلمة المرور');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await AuthService.signInWithEmail(
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (response.user != null) {
        _navigatedAfterAuth = true;

        if (_biometricSupported &&
            !await BiometricAuthService.isEnabledForEmail(email)) {
          if (!mounted) return;
          setState(() => _isLoading = false);
          await _promptEnableBiometric(email: email, password: password);
        }

        if (!mounted) return;
        _showSnackBar('تم تسجيل الدخول بنجاح!', isError: false);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigation()),
        );
      }
    } catch (e) {
      _showSnackBar(AuthService.parseAuthError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
              const SizedBox(height: 12),

              // Header (Logo + EduFlow + Subtitle)
              AuthHeader(
                subtitle: isArabic ? 'تعلم اليوم، انطلق لمستقبلك' : 'Learn today, shape your future',
              ),

              const SizedBox(height: 36),

              // Email Field
              AuthTextField(
                controller: _emailController,
                hintText: AppStrings.emailLabel,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 16),

              // Password Field
              AuthTextField(
                controller: _passwordController,
                hintText: AppStrings.passwordLabel,
                isPassword: true,
                obscureText: _obscurePassword,
                onToggleVisibility: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),

              const SizedBox(height: 14),

              // Options Row: [تذكرني ☑] & [نسيت كلمة المرور؟]
              AuthOptionsRow(
                rememberMe: _rememberMe,
                onRememberMeChanged: (val) => setState(() => _rememberMe = val),
                onForgotPasswordTap: () {
                  ForgotPasswordDialog.show(
                    context,
                    initialEmail: _emailController.text.trim(),
                    onNotify: _showSnackBar,
                  );
                },
              ),

              const SizedBox(height: 24),

              // Login Button
              AuthButton(
                text: AppStrings.signInBtn,
                onTap: _handleLogin,
                isLoading: _isLoading,
              ),

              if (_biometricEnabled) ...[
                const SizedBox(height: 14),
                GlassCard(
                  padding: EdgeInsets.zero,
                  borderRadius: 16,
                  onTap: _isBiometricLoading ? null : _handleBiometricLogin,
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: Center(
                      child: _isBiometricLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: AppColors.primaryLight,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _hasFaceId
                                      ? Icons.face_rounded
                                      : Icons.fingerprint_rounded,
                                  color: AppColors.primaryLight,
                                  size: 24,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  isArabic
                                      ? (_hasFaceId
                                          ? 'الدخول بـ Face ID'
                                          : 'الدخول بالبصمة / Face ID')
                                      : (_hasFaceId
                                          ? 'Sign in with Face ID'
                                          : 'Sign in with Fingerprint / Face ID'),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 26),

              // "أو" Divider
              const OrDivider(),

              const SizedBox(height: 24),

              // Google Auth Button
              SocialAuthButtons(
                onGoogleTap: _handleGoogleSignIn,
                isLoading: _isGoogleLoading,
              ),

              const SizedBox(height: 32),

              // Bottom Prompt
              AuthSwitchPrompt(
                promptText: AppStrings.noAccountYet,
                actionText: AppStrings.createAccountBtn,
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.register);
                },
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
        );
      },
    );
  }
}
