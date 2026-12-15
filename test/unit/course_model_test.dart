import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning_platform/data/app_data.dart';
import 'package:e_learning_platform/models/course_model.dart';

void main() {
  group('CourseModel.fromJson', () {
    test('parses a full json map', () {
      final course = CourseModel.fromJson({
        'id': 7,
        'title': 'Flutter Development',
        'instructor': 'Ahmed Ali',
        'category': 'Programming',
        'rating': 4,
        'level': 'Intermediate',
        'hours': 12,
        'lessons': 30,
        'progress': 60,
        'description': 'Learn Flutter',
      });

      expect(course.id, 7);
      expect(course.title, 'Flutter Development');
      expect(course.instructor, 'Ahmed Ali');
      expect(course.category, 'Programming');
      expect(course.rating, 4.0);
      expect(course.level, 'Intermediate');
      expect(course.hours, 12);
      expect(course.lessons, 30);
      expect(course.progress, 60);
      expect(course.description, 'Learn Flutter');
    });

    test('uses default values when keys are missing', () {
      final course = CourseModel.fromJson({});

      expect(course.id, 0);
      expect(course.title, '');
      expect(course.instructor, '');
      expect(course.category, 'Programming');
      expect(course.rating, 4.8);
      expect(course.level, 'Beginner');
      expect(course.hours, 20);
      expect(course.lessons, 24);
      expect(course.progress, 0);
      expect(course.description, '');
    });
  });

  group('CourseModel.toJson', () {
    test('fromJson(toJson()) gives the same data back', () {
      const original = CourseModel(
        id: 1,
        title: 'UI/UX Design',
        instructor: 'Sara Mohamed',
        category: 'Design',
        rating: 4.9,
        level: 'Beginner',
        hours: 15,
        lessons: 24,
        progress: 35,
        description: 'Learn design',
      );

      final copy = CourseModel.fromJson(original.toJson());

      expect(copy.toJson(), original.toJson());
    });
  });

  group('CourseModel.copyWith', () {
    test('changes only the given field', () {
      const course = CourseModel(
        id: 1,
        title: 'Python',
        instructor: 'Mona',
        category: 'Programming',
        rating: 4.8,
        level: 'Beginner',
        hours: 22,
        lessons: 32,
        progress: 0,
        description: 'd',
      );

      final updated = course.copyWith(progress: 50);

      expect(updated.progress, 50);
      expect(updated.title, 'Python');
      expect(updated.id, 1);
      expect(course.progress, 0);
    });
  });

  group('AppData.courses', () {
    test('every course parses and has valid values', () {
      for (final json in AppData.courses) {
        final course = CourseModel.fromJson(json);
        expect(course.title, isNotEmpty);
        expect(course.progress, inInclusiveRange(0, 100));
        expect(course.rating, inInclusiveRange(0, 5));
      }
    });
  });
}