import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/app_notifier.dart';
import '../../../core/app_strings.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../certificates/screens/certificates_screen.dart';
import '../../certificates/services/certificate_service.dart';
import '../../navigation/screens/main_navigation.dart';
import '../../navigation/widgets/bottom_nav_bar.dart';
import '../../progress/services/user_progress_service.dart';
import '../services/quiz_service.dart';
import 'quiz_screen.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int total;
  final String courseName;

  const ResultScreen({
    super.key,
    required this.score,
    required this.total,
    this.courseName = 'Flutter Development',
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _checkingEligibility = true;
  bool _lessonsCompleted = false;
  bool _certificateIssued = false;

  @override
  void initState() {
    super.initState();
    _checkAndIssueCertificate();
  }

  Future<void> _checkAndIssueCertificate() async {
    final double percentage =
        widget.total > 0 ? (widget.score / widget.total) * 100 : 0.0;
    final bool isPassed = percentage >= 50;

    // Record the attempt
    QuizService.recordAttempt(
      courseName: widget.courseName,
      score: widget.score,
      total: widget.total,
    );

    if (isPassed) {
      final lessonsDone =
          await UserProgressService.isCourseCompletedByTitle(widget.courseName);

      if (lessonsDone) {
        // Both conditions met: 100% lessons + passed quiz! Issue certificate!
        await CertificateService.issueCertificate(courseTitle: widget.courseName);
        if (mounted) {
          setState(() {
            _lessonsCompleted = true;
            _certificateIssued = true;
            _checkingEligibility = false;
          });
        }
        return;
      } else {
        if (mounted) {
          setState(() {
            _lessonsCompleted = false;
            _certificateIssued = false;
            _checkingEligibility = false;
          });
        }
        return;
      }
    }

    if (mounted) {
      setState(() {
        _checkingEligibility = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double percentage =
        widget.total > 0 ? (widget.score / widget.total) * 100 : 0.0;
    final bool isPassed = percentage >= 50;

    return AnimatedBuilder(
      animation: AppNotifier.instance,
      builder: (context, _) {
        final isArabic = AppNotifier.instance.isArabic;

        return Directionality(
          textDirection: AppNotifier.instance.textDirection,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            extendBody: true,
            bottomNavigationBar: BottomNavBar(
              currentIndex: 3, // Quizzes tab is active
              onTap: (index) {
                if (index == 3) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MainNavigation(initialIndex: index),
                    ),
                    (_) => false,
                  );
                }
              },
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 30),

                    // Golden Trophy with glow
                    const Center(
                      child: GoldTrophyWidget(size: 110),
                    ),
                    const SizedBox(height: 20),

                    // Score Title
                    Text(
                      isArabic
                          ? 'نتيجتك ${widget.score}/${widget.total}'
                          : 'Your Score: ${widget.score}/${widget.total}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Eligibility and Feedback Card
                    if (_checkingEligibility) ...[
                      const CircularProgressIndicator(
                        color: AppColors.primaryLight,
                      ),
                      const SizedBox(height: 12),
                    ] else if (_certificateIssued) ...[
                      // Condition 1 & 2 fulfilled: Certificate Unlocked!
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.success, width: 1.2),
                        ),
                        child: Column(
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.workspace_premium_rounded,
                                    color: Color(0xFFFBBF24), size: 26),
                                SizedBox(width: 8),
                                Text(
                                  'تم فتح الشهادة المعتمدة! 🎓',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isArabic
                                  ? 'تهانينا! لقد أكملت 100% من الدروس واجتزت الاختبار بنجاح. تم إصدار شهادتك الرسمية لكورس (${widget.courseName}) الآن.'
                                  : 'Congratulations! You completed all lessons and passed the final exam. Your verified certificate for (${widget.courseName}) is now issued.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else if (isPassed && !_lessonsCompleted) ...[
                      // Quiz passed but lessons not 100% yet
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF38BDF8), width: 1.2),
                        ),
                        child: Column(
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle_rounded,
                                    color: Color(0xFF38BDF8), size: 24),
                                SizedBox(width: 8),
                                Text(
                                  'اجتزت الاختبار بنجاح! 🌟',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isArabic
                                  ? 'أداء رائع! لكن لتفعيل شهادتك المعتمدة، يجب إكمال مشاهدة باقي دروس كورس (${widget.courseName}) لتصل إلى 100%.'
                                  : 'Great performance! To unlock your certificate, please complete the remaining lessons of (${widget.courseName}).',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // Quiz failed
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.warning, width: 1.2),
                        ),
                        child: Text(
                          isArabic
                              ? 'محاولة جيدة! يلزم تحقيق 50% على الأقل في الاختبار لاجتياز الكورس والتأهل للحصول على الشهادة.'
                              : 'Good effort! You need at least 50% score to pass and qualify for the certificate.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 28),

                    // Primary Action Button
                    if (_certificateIssued) ...[
                      GradientButton(
                        height: 52,
                        borderRadius: 16,
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CertificatesScreen(
                                initialCourseTitle: widget.courseName,
                              ),
                            ),
                          );
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.workspace_premium_rounded,
                                color: Colors.white, size: 22),
                            SizedBox(width: 8),
                            Text(
                              'عرض شهادتي المعتمدة 📜',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Retake or Home Action
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuizScreen(courseName: widget.courseName),
                          ),
                        );
                      },
                      child: Text(
                        AppStrings.retakeQuiz,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Illustrated Shiny Golden Trophy
class GoldTrophyWidget extends StatelessWidget {
  final double size;

  const GoldTrophyWidget({
    super.key,
    this.size = 110,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.1,
      child: CustomPaint(
        painter: _GoldTrophyPainter(),
      ),
    );
  }
}

class _GoldTrophyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outer glow behind trophy
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFBBF24).withValues(alpha: 0.25),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.5, h * 0.45), radius: w * 0.55));
    canvas.drawCircle(Offset(w * 0.5, h * 0.45), w * 0.55, glowPaint);

    // 1. Handles (Left and Right)
    final handlePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.07
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFE066),
          Color(0xFFF59E0B),
          Color(0xFFB45309),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Left handle
    final leftHandlePath = Path()
      ..moveTo(w * 0.26, h * 0.22)
      ..cubicTo(
        w * 0.05, h * 0.20,
        w * 0.05, h * 0.46,
        w * 0.30, h * 0.48,
      );
    canvas.drawPath(leftHandlePath, handlePaint);

    // Right handle
    final rightHandlePath = Path()
      ..moveTo(w * 0.74, h * 0.22)
      ..cubicTo(
        w * 0.95, h * 0.20,
        w * 0.95, h * 0.46,
        w * 0.70, h * 0.48,
      );
    canvas.drawPath(rightHandlePath, handlePaint);

    // 2. Trophy Cup Body
    final cupPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFF3B0),
          Color(0xFFFBBF24),
          Color(0xFFF59E0B),
          Color(0xFFD97706),
        ],
        stops: [0.0, 0.35, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(w * 0.2, h * 0.14, w * 0.6, h * 0.48));

    final cupPath = Path()
      ..moveTo(w * 0.24, h * 0.16)
      ..lineTo(w * 0.76, h * 0.16)
      ..lineTo(w * 0.72, h * 0.36)
      ..cubicTo(
        w * 0.70, h * 0.52,
        w * 0.58, h * 0.60,
        w * 0.50, h * 0.61,
      )
      ..cubicTo(
        w * 0.42, h * 0.60,
        w * 0.30, h * 0.52,
        w * 0.28, h * 0.36,
      )
      ..close();
    canvas.drawPath(cupPath, cupPaint);

    // Cup rim highlight (Top oval rim)
    final rimPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFFFF7C2),
          Color(0xFFFDE68A),
          Color(0xFFF59E0B),
        ],
      ).createShader(Rect.fromLTWH(w * 0.22, h * 0.13, w * 0.56, h * 0.06));

    final rimRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.16),
      width: w * 0.53,
      height: h * 0.055,
    );
    canvas.drawOval(rimRect, rimPaint);

    // Cup inner shade
    final innerRimPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFFD97706);
    final innerRimRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.16),
      width: w * 0.45,
      height: h * 0.035,
    );
    canvas.drawOval(innerRimRect, innerRimPaint);

    // Cup vertical shine streak
    final shinePaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.05),
        ],
      ).createShader(Rect.fromLTWH(w * 0.34, h * 0.17, w * 0.06, h * 0.36));

    final shinePath = Path()
      ..moveTo(w * 0.34, h * 0.17)
      ..lineTo(w * 0.40, h * 0.17)
      ..lineTo(w * 0.38, h * 0.52)
      ..lineTo(w * 0.34, h * 0.50)
      ..close();
    canvas.drawPath(shinePath, shinePaint);

    // 3. Trophy Stem
    final stemPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFFDE68A),
          Color(0xFFF59E0B),
          Color(0xFFB45309),
        ],
      ).createShader(Rect.fromLTWH(w * 0.44, h * 0.60, w * 0.12, h * 0.14));

    final stemRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.67),
        width: w * 0.11,
        height: h * 0.14,
      ),
      Radius.circular(w * 0.03),
    );
    canvas.drawRRect(stemRect, stemPaint);

    // Stem ring connector
    final ringPaint = Paint()
      ..color = const Color(0xFFFBBF24)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.62),
        width: w * 0.16,
        height: h * 0.03,
      ),
      ringPaint,
    );

    // 4. Base - Tier 1 (Gold Connector Plate)
    final tier1Paint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFFFF3B0),
          Color(0xFFF59E0B),
          Color(0xFF92400E),
        ],
      ).createShader(Rect.fromLTWH(w * 0.35, h * 0.73, w * 0.30, h * 0.04));

    final tier1Rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.745),
        width: w * 0.32,
        height: h * 0.035,
      ),
      const Radius.circular(3),
    );
    canvas.drawRRect(tier1Rect, tier1Paint);

    // 5. Base - Tier 2 (Pedestal block - Walnut/gold wood finish)
    final pedestalPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF78350F),
          Color(0xFF451A03),
          Color(0xFF291002),
        ],
      ).createShader(Rect.fromLTWH(w * 0.28, h * 0.76, w * 0.44, h * 0.17));

    final pedestalRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.84),
        width: w * 0.44,
        height: h * 0.155,
      ),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(pedestalRect, pedestalPaint);

    // Gold Plaque on Pedestal
    final plaquePaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFFFF3B0),
          Color(0xFFFBBF24),
          Color(0xFFB45309),
        ],
      ).createShader(Rect.fromLTWH(w * 0.34, h * 0.80, w * 0.32, h * 0.08));

    final plaqueRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.84),
        width: w * 0.30,
        height: h * 0.075,
      ),
      const Radius.circular(3),
    );
    canvas.drawRRect(plaqueRect, plaquePaint);

    // Sparkle star on top-left of cup rim
    final starPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final starCenter = Offset(w * 0.28, h * 0.16);
    final starPath = Path()
      ..moveTo(starCenter.dx, starCenter.dy - 6)
      ..quadraticBezierTo(starCenter.dx, starCenter.dy, starCenter.dx + 6, starCenter.dy)
      ..quadraticBezierTo(starCenter.dx, starCenter.dy, starCenter.dx, starCenter.dy + 6)
      ..quadraticBezierTo(starCenter.dx, starCenter.dy, starCenter.dx - 6, starCenter.dy)
      ..quadraticBezierTo(starCenter.dx, starCenter.dy, starCenter.dx, starCenter.dy - 6)
      ..close();
    canvas.drawPath(starPath, starPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
