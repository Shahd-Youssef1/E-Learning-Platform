import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/app_notifier.dart';
import '../../certificates/services/certificate_service.dart';
import '../../courses/services/favorites_service.dart';
import '../../courses/services/subscription_service.dart';
import '../../notifications/services/notification_service.dart';
import '../../progress/services/user_progress_service.dart';
import 'biometric_auth_service.dart';

class AuthService {
  static Future<void>? _initFuture;

  /// Starts Supabase initialization once and returns the shared future so the
  /// animated splash screen can render immediately while initialization finishes.
  static Future<void> ensureInitialized({
    required String url,
    required String publishableKey,
  }) {
    return _initFuture ??= Supabase.initialize(
      url: url,
      publishableKey: publishableKey,
    );
  }

  /// Non-null when [ensureInitialized] has been triggered at app startup.
  static Future<void>? get pendingInitialization => _initFuture;

  static SupabaseClient? get _safeClient {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static SupabaseClient get _client => Supabase.instance.client;

  /// Current signed in user
  static User? get currentUser => _safeClient?.auth.currentUser;

  /// Stream of Supabase auth state changes (used to complete OAuth redirects)
  static Stream<AuthState>? get onAuthStateChange =>
      _safeClient?.auth.onAuthStateChange;

  /// Sync currently authenticated user's profile to Supabase `profiles` table
  static Future<void> syncCurrentUserProfile() async {
    final user = currentUser;
    if (user == null) return;
    final meta = user.userMetadata;
    final name = meta?['full_name']?.toString() ?? meta?['name']?.toString();
    await syncUserProfile(
      userId: user.id,
      email: user.email ?? '',
      fullName: name,
    );
  }

  /// Sign in with email and password, and ensure profile is synced to database
  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password.trim(),
    );

    if (response.user != null) {
      final meta = response.user!.userMetadata;
      final name = meta?['full_name']?.toString() ?? meta?['name']?.toString();
      await syncUserProfile(
        userId: response.user!.id,
        email: response.user!.email ?? email.trim(),
        fullName: name,
      );
    }

    return response;
  }

  /// Sign up with email, password, and optional full name, and sync profile to Supabase database
  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();
    final trimmedName = fullName?.trim();

    final response = await _client.auth.signUp(
      email: trimmedEmail,
      password: trimmedPassword,
      data: trimmedName != null && trimmedName.isNotEmpty
          ? {'full_name': trimmedName, 'name': trimmedName}
          : null,
    );

    AuthResponse finalResponse = response;

    // If session is null, attempt immediate sign-in (in case email confirmation is disabled or auto-logged in)
    if (response.session == null) {
      try {
        final loginRes = await _client.auth.signInWithPassword(
          email: trimmedEmail,
          password: trimmedPassword,
        );
        if (loginRes.session != null) {
          finalResponse = loginRes;
        }
      } catch (_) {
        // Keep original signup response if email confirmation is required
      }
    }

    // Sync user into the 'profiles' table in Supabase
    final user = finalResponse.user ?? response.user;
    if (user != null) {
      await syncUserProfile(
        userId: user.id,
        email: trimmedEmail,
        fullName: trimmedName,
      );
    }

    return finalResponse;
  }

  /// Synchronize / upsert user into the Supabase 'profiles' table
  static Future<void> syncUserProfile({
    required String userId,
    required String email,
    String? fullName,
  }) async {
    try {
      final displayName = (fullName != null && fullName.isNotEmpty)
          ? fullName
          : (email.contains('@') ? email.split('@').first : 'مستخدم جديد');

      await _client.from('profiles').upsert({
        'id': userId,
        'name': displayName,
        'email': email,
        'is_pro': false,
      });
    } catch (e) {
      debugPrint('Supabase profile sync note: $e');
    }
  }

  /// Send password recovery link to email
  static Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: kIsWeb ? null : 'io.supabase.eduflow://login-callback/',
    );
  }

  /// Sign in via Google OAuth
  static Future<bool> signInWithGoogle() async {
    return await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? null : 'io.supabase.eduflow://login-callback/',
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
  }

  /// Load current user's name and email from Supabase Auth & profiles table
  static Future<({String fullName, String email})> getProfileData() async {
    final user = currentUser;
    if (user == null) {
      return (fullName: '', email: '');
    }

    final meta = user.userMetadata;
    String fullName = (meta?['full_name'] ?? meta?['name'] ?? '').toString().trim();
    String email = (user.email ?? '').trim();

    try {
      final data = await _client
          .from('profiles')
          .select('name, email')
          .eq('id', user.id)
          .maybeSingle();

      if (data != null) {
        final dbName = data['name']?.toString().trim() ?? '';
        final dbEmail = data['email']?.toString().trim() ?? '';
        if (fullName.isEmpty && dbName.isNotEmpty) {
          fullName = dbName;
        }
        if (email.isEmpty && dbEmail.isNotEmpty) {
          email = dbEmail;
        }
      }
    } catch (e) {
      debugPrint('Supabase profile fetch note: $e');
    }

    return (fullName: fullName, email: email);
  }

  /// Update user profile in Supabase Auth metadata/email and profiles table.
  /// Returns true if an email confirmation link was dispatched for a new email.
  static Future<bool> updateProfile({
    required String fullName,
    required String email,
  }) async {
    final user = currentUser;
    if (user == null) {
      throw const AuthException('No active user session');
    }

    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();
    final currentEmail = (user.email ?? '').trim();
    final emailChanged = trimmedEmail.isNotEmpty &&
        trimmedEmail.toLowerCase() != currentEmail.toLowerCase();

    final response = await _client.auth.updateUser(
      UserAttributes(
        email: emailChanged ? trimmedEmail : null,
        data: {
          'full_name': trimmedName,
          'name': trimmedName,
        },
      ),
      emailRedirectTo:
          emailChanged && !kIsWeb ? 'io.supabase.eduflow://login-callback/' : null,
    );

    final updatedUser = response.user ?? user;
    final effectiveEmail = updatedUser.email ?? currentEmail;

    try {
      final updatedRows = await _client
          .from('profiles')
          .update({
            'name': trimmedName,
            'email': effectiveEmail,
          })
          .eq('id', user.id)
          .select('id');

      if ((updatedRows as List).isEmpty) {
        await syncUserProfile(
          userId: user.id,
          email: effectiveEmail,
          fullName: trimmedName,
        );
      }
    } catch (e) {
      debugPrint('Supabase profile update note: $e');
    }

    AppNotifier.instance.notifyUserChanged();

    final pendingEmail = updatedUser.newEmail;
    return emailChanged &&
        pendingEmail != null &&
        pendingEmail.isNotEmpty &&
        pendingEmail.toLowerCase() != effectiveEmail.toLowerCase();
  }

  /// Change password for the currently signed-in user in Supabase Auth
  static Future<void> changePassword({required String newPassword}) async {
    if (currentUser == null) {
      throw const AuthException('No active user session');
    }
    await _client.auth.updateUser(
      UserAttributes(password: newPassword.trim()),
    );
  }

  /// Permanently delete user data from Supabase tables and sign out
  static Future<void> deleteAccount() async {
    final user = currentUser;
    if (user == null) {
      throw const AuthException('No active user session');
    }

    final userId = user.id;

    // Remove user-owned rows across Supabase tables (ignore missing/RLS-restricted tables)
    const userTables = [
      'lesson_progress',
      'enrollments',
      'certificates',
      'user_skills',
      'quiz_results',
      'favorites',
      'notifications',
    ];
    for (final table in userTables) {
      try {
        await _client.from(table).delete().eq('user_id', userId);
      } catch (e) {
        debugPrint('Delete from $table note: $e');
      }
    }

    try {
      await _client.from('profiles').delete().eq('id', userId);
    } catch (e) {
      debugPrint('Delete from profiles note: $e');
    }

    // Attempt server-side auth user deletion if a 'delete_user' RPC is configured
    try {
      await _client.rpc('delete_user');
    } catch (e) {
      debugPrint('RPC delete_user note: $e');
    }

    await BiometricAuthService.disableBiometric();
    await signOut();
  }

  /// Sign out current user
  static Future<void> signOut() async {
    UserProgressService.clearCache();
    CertificateService.clearCache();
    SubscriptionService.clearCache();
    FavoritesService.clearCache();
    NotificationService.instance.clearCache();
    await _safeClient?.auth.signOut();
    AppNotifier.instance.notifyUserChanged();
  }

  /// Convert Supabase auth exceptions to friendly bilingual messages
  static String parseAuthError(Object error) {
    final isArabic = AppNotifier.instance.isArabic;

    if (error is AuthException) {
      final msg = error.message.toLowerCase();

      if (msg.contains('no active user session') || msg.contains('session_not_found') || msg.contains('authsessionmissing')) {
        return isArabic
            ? 'يرجى تسجيل الدخول أولاً لتنفيذ هذا الإجراء'
            : 'Please sign in first to perform this action';
      }
      if (msg.contains('invalid login credentials')) {
        return isArabic
            ? 'البريد الإلكتروني أو كلمة المرور غير صحيحة'
            : 'Invalid email or password';
      }
      if (msg.contains('user already registered') || msg.contains('user_already_exists') || msg.contains('email_exists') || msg.contains('already been registered')) {
        return isArabic
            ? 'هذا البريد الإلكتروني مسجل بالفعل لحساب آخر'
            : 'This email is already registered to another account';
      }
      if (msg.contains('same_password') || msg.contains('different from the old password')) {
        return isArabic
            ? 'يجب أن تكون كلمة المرور الجديدة مختلفة عن الحالية'
            : 'New password must be different from your current password';
      }
      if (msg.contains('weak_password') || msg.contains('at least 6')) {
        return isArabic
            ? 'كلمة المرور يجب ألا تقل عن 6 أحرف'
            : 'Password must be at least 6 characters';
      }
      if (msg.contains('email not confirmed') || msg.contains('email_not_confirmed')) {
        return isArabic
            ? 'يرجى تأكيد بريدك الإلكتروني أولاً، أو تعطيل "Confirm email" من لوحة تحكم Supabase'
            : 'Email not confirmed yet. Please verify your email or disable "Confirm email" in Supabase.';
      }
      if (msg.contains('rate limit') || msg.contains('over_email_send_rate_limit')) {
        return isArabic
            ? 'تم تجاوز الحد المجاني لإرسال الإيميلات في سوبابيز (3 إيميلات/ساعة). يرجى المحاولة لاحقاً.'
            : 'Supabase email rate limit exceeded. Please try again later.';
      }
      if (msg.contains('email address') && msg.contains('invalid')) {
        return isArabic
            ? 'يرجى إدخال عنوان بريد إلكتروني صالح (مثال: name@gmail.com)'
            : 'Please enter a valid email address (e.g. name@gmail.com)';
      }
      if (msg.contains('network') || msg.contains('connection')) {
        return isArabic
            ? 'تعذر الاتصال بالخادم، يرجى التحقق من اتصال الإنترنت'
            : 'Network error. Please check your internet connection.';
      }
      return error.message;
    }
    return error.toString();
  }
}
