import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:e_learning_platform/core/app_notifier.dart';
import 'package:e_learning_platform/features/auth/services/auth_service.dart';

void main() {
  tearDown(() => AppNotifier.instance.setLanguage('العربية'));

  test('invalid credentials message in Arabic', () {
    final error = AuthException('Invalid login credentials');

    expect(
      AuthService.parseAuthError(error),
      'البريد الإلكتروني أو كلمة المرور غير صحيحة',
    );
  });

  test('invalid credentials message in English', () {
    AppNotifier.instance.setLanguage('English');
    final error = AuthException('Invalid login credentials');

    expect(AuthService.parseAuthError(error), 'Invalid email or password');
  });

  test('already registered email message in English', () {
    AppNotifier.instance.setLanguage('English');
    final error = AuthException('User already registered');

    expect(
      AuthService.parseAuthError(error),
      'This email is already registered to another account',
    );
  });
}