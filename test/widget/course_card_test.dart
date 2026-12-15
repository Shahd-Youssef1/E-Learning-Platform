import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning_platform/core/app_notifier.dart';
import 'package:e_learning_platform/features/courses/widgets/course_card.dart';
import 'package:e_learning_platform/models/course_model.dart';

const _course = CourseModel(
  id: 1,
  title: 'Flutter Development',
  instructor: 'Ahmed Ali',
  category: 'Programming',
  rating: 4.8,
  level: 'Beginner',
  hours: 20,
  lessons: 30,
  progress: 60,
  description: 'Learn Flutter',
);

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
);

void main() {
  setUp(() => AppNotifier.instance.setLanguage('English'));
  tearDown(() => AppNotifier.instance.setLanguage('العربية'));

  testWidgets('shows title, instructor and lessons count', (tester) async {
    await tester.pumpWidget(_wrap(const CourseCard(course: _course)));

    expect(find.text('Flutter Development'), findsOneWidget);
    expect(find.text('Ahmed Ali'), findsOneWidget);
    expect(find.text('30 lessons'), findsOneWidget);
  });

  testWidgets('tapping the card calls onTap', (tester) async {
    var tapped = false;

    await tester.pumpWidget(_wrap(
      CourseCard(course: _course, onTap: () => tapped = true),
    ));

    await tester.tap(find.text('Flutter Development'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tapped, isTrue);
  });
}