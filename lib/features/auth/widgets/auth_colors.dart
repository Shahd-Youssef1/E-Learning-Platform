import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Unified dark-purple design tokens for authentication screens.
class AuthColors {
  static Color get bgTop => AppColors.bgTop;
  static Color get bgMid => AppColors.bgMid;
  static Color get bgBottom => AppColors.bgBottom;
  static Color get fieldBg => AppColors.surface.withValues(alpha: 0.8);
  static Color get fieldBorder => AppColors.border;
  static Color get textPrimary => AppColors.textPrimary;
  static Color get textMuted => AppColors.textSecondary;
  static Color get textDim => AppColors.textSecondary;
  static const Color purpleGlow = AppColors.primaryLight;
  static const Color pinkAccent = AppColors.accent;
}
