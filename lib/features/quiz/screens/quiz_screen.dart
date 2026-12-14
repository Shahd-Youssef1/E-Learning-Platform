import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/animated_tap_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/gradient_progress_bar.dart';
import '../../../models/quiz_model.dart';
import '../services/quiz_service.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String courseName;

  const QuizScreen({super.key, this.courseName = 'Flutter Development'});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedAnswerIndex;
  bool _answered = false;

  bool _isLoading = true;
  List<QuizModel> _questions = [];

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    final questions = await QuizService.fetchQuestionsByCourse(
      widget.courseName,
    );
    if (!mounted) return;
    setState(() {
      _questions = questions;
      _isLoading = false;
    });
  }

  void _answerQuestion(int index) {
    if (_answered) return;
    setState(() {
      _selectedAnswerIndex = index;
      _answered = true;
      if (index == _questions[_currentIndex].correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswerIndex = null;
        _answered = false;
      });
    } else {
      QuizService.recordAttempt(
        courseName: widget.courseName,
        score: _score,
        total: _questions.length,
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            score: _score,
            total: _questions.length,
            courseName: widget.courseName,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppNotifier.instance,
      builder: (context, _) {
        final isArabic = AppNotifier.instance.isArabic;

        return Directionality(
          textDirection: AppNotifier.instance.textDirection,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryMedium,
                      ),
                    )
                  : _questions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isArabic
                                    ? 'لا توجد أسئلة متاحة لهذا المسار حالياً'
                                    : 'No questions available for this track yet',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(AppStrings.back),
                              ),
                            ],
                          ),
                        )
                      : _buildQuizContent(isArabic),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuizContent(bool isArabic) {
    final currentQ = _questions[_currentIndex];
    final double progress = (_currentIndex + 1) / _questions.length;
    final isLastQuestion = _currentIndex == _questions.length - 1;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      children: [
        // Top Bar: Back button, Title & Question index, Score Pill
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back Arrow + Title and Subtitle
            Row(
              children: [
                AnimatedTapIcon(
                  icon: Icons.arrow_back_rounded,
                  size: 22,
                  tooltip: isArabic ? 'رجوع' : 'Back',
                  onTap: () => Navigator.pop(context),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.quizzesTitle,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      isArabic
                          ? 'السؤال ${_currentIndex + 1} من ${_questions.length}'
                          : 'Question ${_currentIndex + 1} of ${_questions.length}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Score Pill (النتيجة X)
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              borderRadius: 20,
              color: AppColors.surfacePurple.withValues(alpha: 0.8),
              child: Text(
                'النتيجة $_score',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Glowing Gradient Progress Bar
        GradientProgressBar(value: progress),
        const SizedBox(height: 20),

        // Question Card
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
          child: Text(
            currentQ.question,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Options (Choices)
        for (int i = 0; i < currentQ.options.length; i++) ...[
          _buildOptionCard(i, currentQ),
          const SizedBox(height: 12),
        ],

        // Explanation Box (shown after user answers)
        if (_answered && currentQ.explanation.isNotEmpty) ...[
          const SizedBox(height: 6),
          GlassCard(
            padding: const EdgeInsets.all(16),
            borderRadius: 16,
            borderColor: AppColors.borderStrong,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_rounded,
                  color: AppColors.warning,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    currentQ.explanation,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        const SizedBox(height: 10),

        // Next Question Button
        _answered
            ? GradientButton(
                onPressed: _nextQuestion,
                height: 50,
                borderRadius: 16,
                child: Text(
                  isLastQuestion ? AppStrings.finishQuiz : AppStrings.nextQuestion,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              )
            : GlassCard(
                padding: const EdgeInsets.symmetric(vertical: 14),
                borderRadius: 16,
                child: Center(
                  child: Text(
                    isLastQuestion ? AppStrings.finishQuiz : AppStrings.nextQuestion,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildOptionCard(int index, QuizModel question) {
    final isSelected = _selectedAnswerIndex == index;
    final isCorrect = question.correctIndex == index;

    Color borderColor = AppColors.border;
    Color bgColor = AppColors.surface;

    if (_answered) {
      if (isCorrect) {
        borderColor = const Color(
          0xFF10B981,
        ); // Green border for correct answer
        bgColor = const Color(0xFF10B981).withValues(alpha: 0.12);
      } else if (isSelected && !isCorrect) {
        borderColor = const Color(0xFFEF4444); // Red border for wrong answer
        bgColor = const Color(0xFFEF4444).withValues(alpha: 0.12);
      }
    }

    return InkWell(
      onTap: () => _answerQuestion(index),
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: isSelected || (_answered && isCorrect) ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            question.options[index],
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _answered && isCorrect
                  ? const Color(0xFF34D399)
                  : _answered && isSelected && !isCorrect
                  ? const Color(0xFFF87171)
                  : AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
