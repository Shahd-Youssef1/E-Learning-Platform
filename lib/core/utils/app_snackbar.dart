import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Shared floating SnackBar utility used across screens to avoid duplicated boilerplate.
class AppSnackBar {
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 2),
  }) {
    final bg =
        backgroundColor ?? (isError ? AppColors.danger : AppColors.success);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: bg,
          behavior: SnackBarBehavior.floating,
          duration: duration,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      );
  }
}
