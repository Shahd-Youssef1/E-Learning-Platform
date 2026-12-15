import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning_platform/core/app_notifier.dart';
import 'package:e_learning_platform/core/theme/app_colors.dart';
import 'package:e_learning_platform/features/courses/widgets/course_card.dart';

void main() {
  tearDown(() => AppNotifier.instance.setLanguage('العربية'));

  group('getCategoryIcon', () {
    test('returns the right icon for each category', () {
      expect(getCategoryIcon('Design'), Icons.palette_rounded);
      expect(getCategoryIcon('Programming'), Icons.laptop_chromebook_rounded);
      expect(getCategoryIcon('Marketing'), Icons.campaign_rounded);
      expect(getCategoryIcon('Data'), Icons.bar_chart_rounded);
    });

    test('understands Arabic category names', () {
      expect(getCategoryIcon('تصميم'), Icons.palette_rounded);
      expect(getCategoryIcon('بيانات'), Icons.bar_chart_rounded);
    });

    test('ignores letter case', () {
      expect(getCategoryIcon('DESIGN'), Icons.palette_rounded);
    });

    test('unknown category falls back to the school icon', () {
      expect(getCategoryIcon('Cooking'), Icons.school_rounded);
    });
  });

  group('getCategoryColor', () {
    test('returns the category colors from AppColors', () {
      expect(getCategoryColor('Design'), AppColors.catDesign);
      expect(getCategoryColor('Programming'), AppColors.catProgramming);
      expect(getCategoryColor('Marketing'), AppColors.catMarketing);
      expect(getCategoryColor('Data'), AppColors.catData);
    });

    test('unknown category falls back to primaryMedium', () {
      expect(getCategoryColor('Cooking'), AppColors.primaryMedium);
    });
  });

  group('formatLevel', () {
    test('Arabic labels by default', () {
      expect(formatLevel('Beginner'), 'مبتدئ');
      expect(formatLevel('intermediate'), 'متوسط');
      expect(formatLevel('Advanced'), 'متقدم');
    });

    test('English labels when language is English', () {
      AppNotifier.instance.setLanguage('English');

      expect(formatLevel('beginner'), 'Beginner');
      expect(formatLevel(' Advanced '), 'Advanced');
    });

    test('unknown level is returned as is', () {
      expect(formatLevel('Expert'), 'Expert');
    });
  });
}