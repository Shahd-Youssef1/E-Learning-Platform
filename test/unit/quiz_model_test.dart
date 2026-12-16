import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning_platform/models/quiz_model.dart';

void main() {
  group('QuizModel.fromJson', () {
    test('parses snake_case keys (Supabase format)', () {
      final quiz = QuizModel.fromJson({
        'id': 5,
        'course_name': 'Flutter',
        'question': 'What is Flutter?',
        'options': ['Language', 'UI framework', 'Database'],
        'correct_index': 1,
        'explanation': 'Flutter is a UI framework.',
      });

      expect(quiz.id, '5');
      expect(quiz.courseName, 'Flutter');
      expect(quiz.question, 'What is Flutter?');
      expect(quiz.options, ['Language', 'UI framework', 'Database']);
      expect(quiz.correctIndex, 1);
      expect(quiz.explanation, 'Flutter is a UI framework.');
    });

    test('accepts camelCase correctIndex (AppData format)', () {
      final quiz = QuizModel.fromJson({
        'question': 'Q',
        'options': ['a', 'b'],
        'correctIndex': 1,
      });

      expect(quiz.correctIndex, 1);
    });

    test('uses defaults when keys are missing', () {
      final quiz = QuizModel.fromJson({});

      expect(quiz.id, '');
      expect(quiz.courseName, '');
      expect(quiz.question, '');
      expect(quiz.options, isEmpty);
      expect(quiz.correctIndex, 0);
      expect(quiz.explanation, '');
    });
  });

  group('QuizModel.toJson', () {
    test('writes snake_case keys', () {
      const quiz = QuizModel(
        id: '1',
        courseName: 'Dart',
        question: 'Q',
        options: ['a', 'b'],
        correctIndex: 0,
        explanation: 'e',
      );

      final json = quiz.toJson();

      expect(json['course_name'], 'Dart');
      expect(json['correct_index'], 0);
      expect(json['options'], ['a', 'b']);
    });
  });
}