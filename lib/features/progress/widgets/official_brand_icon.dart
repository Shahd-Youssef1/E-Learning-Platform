import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Famous Official Brand Logos for Courses
class OfficialBrandIcon extends StatelessWidget {
  final String title;
  final String category;
  final double size;

  const OfficialBrandIcon({
    super.key,
    required this.title,
    required this.category,
    this.size = 46,
  });

  @override
  Widget build(BuildContext context) {
    final lowerTitle = title.toLowerCase();
    final lowerCat = category.toLowerCase();

    Widget logo;

    if (lowerTitle.contains('flutter') || lowerCat.contains('flutter')) {
      logo = const FlutterBrandLogo();
    } else if (lowerTitle.contains('graphic') ||
        lowerTitle.contains('جرافيك')) {
      logo = const IllustratorBrandLogo();
    } else if (lowerTitle.contains('ui') ||
        lowerTitle.contains('ux') ||
        lowerTitle.contains('design') ||
        lowerCat.contains('design')) {
      logo = const FigmaBrandLogo();
    } else if (lowerTitle.contains('javascript') || lowerTitle.contains('js')) {
      logo = const JavaScriptBrandLogo();
    } else if (lowerTitle.contains('market') || lowerTitle.contains('تسويق')) {
      logo = const GoogleAdsBrandLogo();
    } else if (lowerTitle.contains('python') || lowerTitle.contains('بايثون')) {
      logo = const PythonBrandLogo();
    } else if (lowerTitle.contains('data') ||
        lowerTitle.contains('بيانات') ||
        lowerTitle.contains('analysis')) {
      logo = const PowerBiBrandLogo();
    } else {
      logo = const Icon(
        Icons.school_rounded,
        color: AppColors.primaryLight,
        size: 24,
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfacePurple,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
      child: Center(child: logo),
    );
  }
}

/// Official Flutter Logo
class FlutterBrandLogo extends StatelessWidget {
  const FlutterBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const FlutterLogo(size: 24);
  }
}

/// Official Figma Logo (5 iconic colored shapes, completely overflow-safe)
class FigmaBrandLogo extends StatelessWidget {
  const FigmaBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    const double w = 8.5;
    const double h = 8.5;

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Top Row: Orange-Red (#F24E1E) & Coral (#FF7262)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: w,
              height: h,
              decoration: const BoxDecoration(
                color: Color(0xFFF24E1E),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(4.25),
                  bottomLeft: Radius.circular(4.25),
                ),
              ),
            ),
            const SizedBox(width: 1),
            Container(
              width: w,
              height: h,
              decoration: const BoxDecoration(
                color: Color(0xFFFF7262),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(4.25),
                  bottomRight: Radius.circular(4.25),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 1),
        // Middle Row: Purple (#A259FF) & Cyan (#1ABCFE)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: w,
              height: h,
              decoration: const BoxDecoration(
                color: Color(0xFFA259FF),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(4.25),
                  bottomLeft: Radius.circular(4.25),
                ),
              ),
            ),
            const SizedBox(width: 1),
            Container(
              width: w,
              height: h,
              decoration: const BoxDecoration(
                color: Color(0xFF1ABCFE),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 1),
        // Bottom Row: Green (#0ACF83)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: w,
              height: h,
              decoration: const BoxDecoration(
                color: Color(0xFF0ACF83),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(4.25),
                  bottomLeft: Radius.circular(4.25),
                  bottomRight: Radius.circular(4.25),
                ),
              ),
            ),
            const SizedBox(width: w + 1),
          ],
        ),
      ],
    );
  }
}

/// Official Adobe Illustrator Logo for Graphic Design
class IllustratorBrandLogo extends StatelessWidget {
  const IllustratorBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 25,
      height: 25,
      decoration: BoxDecoration(
        color: const Color(0xFF260800),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: const Color(0xFFFF9A00), width: 1.5),
      ),
      child: const Center(
        child: Text(
          'Ai',
          style: TextStyle(
            color: Color(0xFFFF9A00),
            fontWeight: FontWeight.w900,
            fontSize: 13,
            fontFamily: 'Roboto',
          ),
        ),
      ),
    );
  }
}

/// Official JavaScript Logo (Iconic yellow square with black JS)
class JavaScriptBrandLogo extends StatelessWidget {
  const JavaScriptBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 25,
      height: 25,
      decoration: BoxDecoration(
        color: const Color(0xFFF7DF1E),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 2,
            bottom: -1,
            child: Text(
              'JS',
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.9),
                fontWeight: FontWeight.w900,
                fontSize: 13,
                fontFamily: 'Roboto',
                letterSpacing: -1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Official Google Ads / Marketing Logo
class GoogleAdsBrandLogo extends StatelessWidget {
  const GoogleAdsBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 25,
      height: 25,
      child: CustomPaint(painter: _GoogleAdsPainter()),
    );
  }
}

class _GoogleAdsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintYellow = Paint()
      ..color = const Color(0xFFFBBC04)
      ..style = PaintingStyle.fill;

    final paintBlue = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;

    final paintGreen = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.fill;

    // Left slanted yellow capsule
    canvas.save();
    canvas.translate(size.width * 0.35, size.height * 0.5);
    canvas.rotate(-0.55);
    final rrectYellow = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 6.5, height: 20),
      const Radius.circular(4),
    );
    canvas.drawRRect(rrectYellow, paintYellow);
    canvas.restore();

    // Right slanted blue capsule
    canvas.save();
    canvas.translate(size.width * 0.65, size.height * 0.5);
    canvas.rotate(0.55);
    final rrectBlue = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 6.5, height: 20),
      const Radius.circular(4),
    );
    canvas.drawRRect(rrectBlue, paintBlue);
    canvas.restore();

    // Bottom green dot
    canvas.drawCircle(
      Offset(size.width * 0.28, size.height * 0.74),
      3.5,
      paintGreen,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Official Python Logo (Blue and Yellow snakes)
class PythonBrandLogo extends StatelessWidget {
  const PythonBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 25,
      height: 25,
      child: CustomPaint(painter: _PythonLogoPainter()),
    );
  }
}

class _PythonLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bluePaint = Paint()..color = const Color(0xFF3776AB);
    final yellowPaint = Paint()..color = const Color(0xFFFFD43B);
    final whitePaint = Paint()..color = Colors.white;

    // Top-left blue snake
    final bluePath = Path()
      ..moveTo(size.width * 0.5, size.height * 0.1)
      ..quadraticBezierTo(
        size.width * 0.15,
        size.height * 0.1,
        size.width * 0.15,
        size.height * 0.4,
      )
      ..lineTo(size.width * 0.15, size.height * 0.55)
      ..lineTo(size.width * 0.35, size.height * 0.55)
      ..lineTo(size.width * 0.35, size.height * 0.4)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.3,
        size.width * 0.5,
        size.height * 0.3,
      )
      ..lineTo(size.width * 0.65, size.height * 0.3)
      ..lineTo(size.width * 0.65, size.height * 0.1)
      ..close();
    canvas.drawPath(bluePath, bluePaint);
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.2),
      1.5,
      whitePaint,
    );

    // Bottom-right yellow snake
    final yellowPath = Path()
      ..moveTo(size.width * 0.5, size.height * 0.9)
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.9,
        size.width * 0.85,
        size.height * 0.6,
      )
      ..lineTo(size.width * 0.85, size.height * 0.45)
      ..lineTo(size.width * 0.65, size.height * 0.45)
      ..lineTo(size.width * 0.65, size.height * 0.6)
      ..quadraticBezierTo(
        size.width * 0.65,
        size.height * 0.7,
        size.width * 0.5,
        size.height * 0.7,
      )
      ..lineTo(size.width * 0.35, size.height * 0.7)
      ..lineTo(size.width * 0.35, size.height * 0.9)
      ..close();
    canvas.drawPath(yellowPath, yellowPaint);
    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.8),
      1.5,
      whitePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Official Power BI Logo (Golden tiered bars)
class PowerBiBrandLogo extends StatelessWidget {
  const PowerBiBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 4,
            height: 9,
            decoration: BoxDecoration(
              color: const Color(0xFFF2C811),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 2.5),
          Container(
            width: 4,
            height: 15,
            decoration: BoxDecoration(
              color: const Color(0xFFE6AD10),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 2.5),
          Container(
            width: 4,
            height: 21,
            decoration: BoxDecoration(
              color: const Color(0xFFD19000),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
