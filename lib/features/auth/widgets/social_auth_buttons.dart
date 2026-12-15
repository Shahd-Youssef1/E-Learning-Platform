import 'package:flutter/material.dart';
import '../../../core/app_notifier.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';

class SocialAuthButtons extends StatelessWidget {
  final VoidCallback onGoogleTap;
  final bool isLoading;

  const SocialAuthButtons({
    super.key,
    required this.onGoogleTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = AppNotifier.instance.isArabic;

    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: 16,
      onTap: isLoading ? null : onGoogleTap,
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.primaryLight,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildGoogleIcon(),
                    const SizedBox(width: 10),
                    Text(
                      isArabic
                          ? 'المتابعة بحساب Google'
                          : 'Continue with Google',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildGoogleIcon() {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: const Text(
        'G',
        style: TextStyle(
          color: Color(0xFF4285F4),
          fontSize: 15,
          fontWeight: FontWeight.w900,
          fontFamily: 'Roboto',
        ),
      ),
    );
  }
}
