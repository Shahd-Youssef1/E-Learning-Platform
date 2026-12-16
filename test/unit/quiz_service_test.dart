import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning_platform/features/quiz/services/quiz_service.dart';

void main() {
  group('QuizService.recordAttempt / isQuizPassed', () {
    test('75% is a pass', () {
      QuizService.recordAttempt(courseName: 'Alpha Course', score: 3, total: 4);

      expect(QuizService.isQuizPassed('Alpha Course'), isTrue);
    });

    test('exactly 50% is still a pass', () {
      QuizService.recordAttempt(courseName: 'Beta Course', score: 2, total: 4);

      expect(QuizService.isQuizPassed('Beta Course'), isTrue);
    });

    test('25% is a fail', () {
      QuizService.recordAttempt(courseName: 'Gamma Course', score: 1, total: 4);

      expect(QuizService.isQuizPassed('Gamma Course'), isFalse);
    });

    test('total = 0 does not crash and counts as fail', () {
      QuizService.recordAttempt(courseName: 'Delta Course', score: 0, total: 0);

      expect(QuizService.isQuizPassed('Delta Course'), isFalse);
    });

    test('course name matching ignores case and spaces', () {
      QuizService.recordAttempt(courseName: 'Epsilon Course', score: 4, total: 4);

      expect(QuizService.isQuizPassed('  epsilon course '), isTrue);
    });

    test('a course that was never attempted is not passed', () {
      expect(QuizService.isQuizPassed('Never Attempted'), isFalse);
    });
  });

  group('QuizService.getAttempts', () {
    test('a new attempt for the same course replaces the old one', () {
      QuizService.recordAttempt(courseName: 'Zeta Course', score: 0, total: 4);
      final before = QuizService.getAttempts().length;

      QuizService.recordAttempt(courseName: 'Zeta Course', score: 4, total: 4);

      expect(QuizService.getAttempts().length, before); // مفيش تكرار
      expect(QuizService.isQuizPassed('Zeta Course'), isTrue);
    });

    test('stores score, total and percentage', () {
      QuizService.recordAttempt(courseName: 'Eta Course', score: 3, total: 4);

      final attempt = QuizService.getAttempts()
          .firstWhere((a) => a['courseName'] == 'Eta Course');

      expect(attempt['score'], 3);
      expect(attempt['total'], 4);
      expect(attempt['percentage'], 75.0);
      expect(attempt['isPassed'], true);
    });

    test('newest attempt comes first', () {
      QuizService.recordAttempt(courseName: 'Theta Course', score: 1, total: 2);
      QuizService.recordAttempt(courseName: 'Iota Course', score: 1, total: 2);

      expect(QuizService.getAttempts().first['courseName'], 'Iota Course');
    });

    test('returned list cannot be modified from outside', () {
      expect(
            () => QuizService.getAttempts().add({'courseName': 'hack'}),
        throwsUnsupportedError,
      );
    });
  });
}