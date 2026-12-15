import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:e_learning_platform/core/app_pages.dart';
import 'package:e_learning_platform/core/app_strings.dart';
import 'package:e_learning_platform/features/auth/screens/login_in.dart';
import 'package:e_learning_platform/features/auth/screens/register_screen.dart';

// الخطوة 1: مسار تسجيل الدخول (من غير إنترنت ولا Supabase)
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: const LoginInScreen(), routes: AppPages.routes),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('empty form shows a validation message', (tester) async {
    await pumpLogin(tester);

    final signIn = find.text(AppStrings.signInBtn);
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('يرجى إدخال البريد الإلكتروني وكلمة المرور'), findsOneWidget);
  });

  testWidgets('create account link opens the register screen', (tester) async {
    await pumpLogin(tester);

    final createAccount = find.text(AppStrings.createAccountBtn);
    await tester.ensureVisible(createAccount);
    await tester.tap(createAccount);
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(RegisterScreen), findsOneWidget);
  });
}