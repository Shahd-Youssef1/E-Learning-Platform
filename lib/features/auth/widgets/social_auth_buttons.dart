import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';

class SocialAuthButtons extends StatelessWidget {
  final VoidCallback onGoogleTap;
  final VoidCallback onAppleTap;

  const SocialAuthButtons({
    super.key,
    required this.onGoogleTap,
    required this.onAppleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Google Button
        Expanded(
          child: _buildSocialCard(
            onTap: onGoogleTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildGoogleIcon(),
                const SizedBox(width: 8),
                const Text(
                  'Google',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 14),

        // Apple Button with Real Apple Logo
        Expanded(
          child: _buildSocialCard(
            onTap: onAppleTap,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Apple',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.apple, color: AppColors.textPrimary, size: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialCard({
    required VoidCallback onTap,
    required Widget child,
  }) {
    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: 16,
      onTap: onTap,
      child: SizedBox(
        height: 52,
        child: Center(child: child),
      ),
    );
  }

  Widget _buildGoogleIcon() {
    return const Text(
      'G',
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 17,
        fontWeight: FontWeight.w800,
        fontFamily: 'Roboto',
      ),
    );
  }
}
