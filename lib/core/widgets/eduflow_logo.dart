import 'dart:ui';
import 'package:flutter/material.dart';

/// CustomPainter rendering the EduFlow rounded-square gradient logo, open book
/// pages, progressive cubic wave stroke, and trailing lavender dot in a 512x512
/// virtual coordinate space.
class EduFlowLogoPainter extends CustomPainter {
  final double book;
  final double wave;
  final double dot;

  const EduFlowLogoPainter({
    this.book = 1.0,
    this.wave = 1.0,
    this.dot = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 512.0, size.height / 512.0);

    const bgRect = Rect.fromLTWH(0, 0, 512, 512);
    final bgRRect = RRect.fromRectAndRadius(bgRect, const Radius.circular(120));

    // Rounded-square gradient background (#7C3AED -> #C026D3)
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF7C3AED),
          Color(0xFFC026D3),
        ],
      ).createShader(bgRect);
    canvas.drawRRect(bgRRect, bgPaint);

    // Soft top-left radial highlight
    final highlightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.38, -0.45),
        radius: 0.72,
        colors: [
          Colors.white.withValues(alpha: 0.28),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(bgRect);
    canvas.drawRRect(bgRRect, highlightPaint);

    // Open-book pages (left alpha 1.0, right alpha 0.82)
    final bookProgress = book.clamp(0.0, 1.0);
    if (bookProgress > 0) {
      canvas.save();
      canvas.translate(0, (1.0 - bookProgress) * 28.0);

      final leftPage = Path()
        ..moveTo(106, 260)
        ..quadraticBezierTo(180, 242, 254, 274)
        ..lineTo(254, 404)
        ..quadraticBezierTo(180, 376, 106, 390)
        ..close();
      canvas.drawPath(
        leftPage,
        Paint()..color = Colors.white.withValues(alpha: bookProgress),
      );

      final rightPage = Path()
        ..moveTo(258, 274)
        ..quadraticBezierTo(332, 242, 406, 260)
        ..lineTo(406, 390)
        ..quadraticBezierTo(332, 376, 258, 404)
        ..close();
      canvas.drawPath(
        rightPage,
        Paint()..color = Colors.white.withValues(alpha: 0.82 * bookProgress),
      );

      canvas.restore();
    }

    // Progressive wavy flow path
    final waveProgress = wave.clamp(0.0, 1.0);
    const waveEnd = Offset(380, 126);
    if (waveProgress > 0) {
      final wavePath = Path()
        ..moveTo(106, 198)
        ..cubicTo(166, 152, 212, 226, 276, 198)
        ..cubicTo(324, 176, 350, 146, waveEnd.dx, waveEnd.dy);

      final wavePaint = Paint()
        ..color = const Color(0xFFF3E8FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      for (final PathMetric metric in wavePath.computeMetrics()) {
        final segment = metric.extractPath(0, metric.length * waveProgress);
        canvas.drawPath(segment, wavePaint);
      }
    }

    // Lavender dot (#E9D5FF, radius 18) at end of the wave
    final dotScale = dot.clamp(0.0, 1.35);
    if (dotScale > 0) {
      final dotPaint = Paint()
        ..color = const Color(0xFFE9D5FF).withValues(alpha: dot.clamp(0.0, 1.0));
      canvas.drawCircle(waveEnd, 18.0 * dotScale, dotPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant EduFlowLogoPainter oldDelegate) {
    return oldDelegate.book != book ||
        oldDelegate.wave != wave ||
        oldDelegate.dot != dot;
  }
}

/// Convenience widget displaying [EduFlowLogoPainter] at a given logical [size].
class EduFlowLogo extends StatelessWidget {
  final double size;
  final double book;
  final double wave;
  final double dot;

  const EduFlowLogo({
    super.key,
    this.size = 116,
    this.book = 1.0,
    this.wave = 1.0,
    this.dot = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: EduFlowLogoPainter(
          book: book,
          wave: wave,
          dot: dot,
        ),
      ),
    );
  }
}
