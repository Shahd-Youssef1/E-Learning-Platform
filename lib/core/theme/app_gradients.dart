import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppGradients {
  static const LinearGradient background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.bgTop,
      AppColors.bgMid,
      AppColors.bgMid,
      AppColors.bgBottom,
    ],
    stops: [0.0, 0.3, 0.7, 1.0],
  );

  static const LinearGradient card = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.primary,
      AppColors.accent,
    ],
  );

  static const LinearGradient button = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [
      AppColors.primary,
      AppColors.primaryLight,
    ],
  );

  static const LinearGradient progress = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [
      AppColors.primary,
      Color(0xFFE9D5FF),
    ],
  );
}
