import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:e_learning_platform/core/app_pages.dart';
import 'package:e_learning_platform/core/app_strings.dart';
import 'package:e_learning_platform/features/navigation/screens/main_navigation.dart';
import 'package:e_learning_platform/features/navigation/widgets/bottom_nav_bar.dart';

// الخطوة 2: التنقل بين تابات الـ MainNavigation (من غير تسجيل دخول)
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://wgnxliayvyaxiwvlasnn.supabase.co',
      anonKey: 'sb_publishable_a8e6uTO5sK0CIjf6Jbm_kg_MTtEoH8R',
    );
  });

  // بنلاقي النص جوه البار السفلي بس، عشان نفس الكلمة ممكن تتكرر في شاشات تانية
  Finder navItem(String label) => find.descendant(
    of: find.byType(BottomNavBar),
    matching: find.text(label),
  );

  testWidgets('bottom bar switches between Home and Courses', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: const MainNavigation(), routes: AppPages.routes),
    );
    await tester.pump(const Duration(seconds: 2));

    // الرئيسية هي الأولى، فعنوان شاشة الكورسات لسه مش ظاهر
    expect(navItem(AppStrings.navHome), findsOneWidget);
    expect(find.text(AppStrings.allCourses), findsNothing);

    // اضغطي على الكورسات
    await tester.tap(navItem(AppStrings.navCourses));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(AppStrings.allCourses), findsOneWidget);

    // ارجعي للرئيسية
    await tester.tap(navItem(AppStrings.navHome));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(AppStrings.allCourses), findsNothing);
  });
}