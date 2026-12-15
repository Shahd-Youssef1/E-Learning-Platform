import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning_platform/core/app_notifier.dart';
import 'package:e_learning_platform/core/app_strings.dart';

void main() {
  tearDown(() => AppNotifier.instance.setLanguage('العربية'));

  test('strings are Arabic by default', () {
    expect(AppStrings.navHome, 'الرئيسية');
    expect(AppStrings.signInBtn, 'تسجيل الدخول');
  });

  test('strings switch to English when language changes', () {
    AppNotifier.instance.setLanguage('English');

    expect(AppStrings.navHome, 'Home');
    expect(AppStrings.navCourses, 'Courses');
    expect(AppStrings.signInBtn, 'Sign In');
  });
}