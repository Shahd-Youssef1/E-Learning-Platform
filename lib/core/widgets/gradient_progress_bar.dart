import 'package:flutter/material.dart';
import '../theme/app_gradients.dart';

class GradientProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final double borderRadius;
  final Color trackColor;
  final Gradient? gradient;

  const GradientProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.borderRadius = 8,
    this.trackColor = Colors.white12,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final radius = BorderRadius.circular(borderRadius);

    return ClipRRect(
      borderRadius: radius,
      child: Container(
        height: height,
        width: double.infinity,
        color: trackColor,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: clamped,
            heightFactor: 1.0,
            child: Container(
              decoration: BoxDecoration(
                gradient: gradient ?? AppGradients.progress,
                borderRadius: radius,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
