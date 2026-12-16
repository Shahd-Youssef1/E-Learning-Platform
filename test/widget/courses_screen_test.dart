import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:e_learning_platform/core/app_notifier.dart';
import 'package:e_learning_platform/core/app_strings.dart';
import 'package:e_learning_platform/features/courses/screens/courses_screen.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://wgnxliayvyaxiwvlasnn.supabase.co',
      anonKey: 'sb_publishable_a8e6uTO5sK0CIjf6Jbm_kg_MTtEoH8R',
    );
  });

  setUp(() => AppNotifier.instance.setLanguage('English'));
  tearDown(() => AppNotifier.instance.setLanguage('العربية'));

  void setPhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('shows title, search field and all filter chips', (tester) async {
    setPhoneSize(tester);

    await tester.pumpWidget(const MaterialApp(home: CoursesScreen()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(AppStrings.allCourses), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    for (final label in ['All', 'Programming', 'Design', 'Marketing', 'Data']) {
      expect(
        find.text(label, skipOffstage: false),
        findsOneWidget,
      );
    }
  });

  testWidgets('shows the empty message when there are no courses', (tester) async {
    setPhoneSize(tester);

    await tester.pumpWidget(const MaterialApp(home: CoursesScreen()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(AppStrings.noCoursesAvailable), findsOneWidget);
  });

  testWidgets('tapping a filter and typing in search do not crash', (tester) async {
    setPhoneSize(tester);

    await tester.pumpWidget(const MaterialApp(home: CoursesScreen()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('Design'));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump();

    expect(find.text(AppStrings.noCoursesAvailable), findsOneWidget);
  });

  testWidgets('initialQuery is written in the search field', (tester) async {
    setPhoneSize(tester);

    await tester.pumpWidget(
      const MaterialApp(home: CoursesScreen(initialQuery: 'Flutter')),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Flutter'), findsOneWidget);
  });
}