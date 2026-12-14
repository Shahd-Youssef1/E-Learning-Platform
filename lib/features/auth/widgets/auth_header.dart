import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import 'auth_colors.dart';

class AuthHeader extends StatelessWidget {
  final String subtitle;
  final double logoSize;
  final TextStyle? subtitleStyle;

  const AuthHeader({
    super.key,
    required this.subtitle,
    this.logoSize = 96,
    this.subtitleStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // App Logo with glowing gradient border
        Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(logoSize * 0.29),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AuthColors.pinkAccent,
                AuthColors.purpleGlow,
                AppColors.primary,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AuthColors.purpleGlow.withValues(alpha: 0.35),
                blurRadius: 28,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.all(2.5),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(logoSize * 0.26),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF2E175B),
                  Color(0xFF1E103D),
                ],
              ),
            ),
            child: Center(
              child: Icon(
                Icons.school_rounded,
                size: logoSize * 0.48,
                color: Colors.white,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Brand Name (EduFlow)
        const Row(
          textDirection: TextDirection.ltr,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Edu',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              'Flow',
              style: TextStyle(
                color: AppColors.primaryLight,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // Subtitle (Enhanced Typography)
        Text(
          subtitle,
          style: subtitleStyle ??
              GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

