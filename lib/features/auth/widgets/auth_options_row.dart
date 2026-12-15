import 'package:flutter/material.dart';
import '../../../core/app_strings.dart';
import '../../../core/theme/app_colors.dart';

class AuthOptionsRow extends StatelessWidget {
  final bool rememberMe;
  final ValueChanged<bool> onRememberMeChanged;
  final VoidCallback onForgotPasswordTap;

  const AuthOptionsRow({
    super.key,
    required this.rememberMe,
    required this.onRememberMeChanged,
    required this.onForgotPasswordTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Start: Remember me / تذكرني
        GestureDetector(
          onTap: () => onRememberMeChanged(!rememberMe),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  color: rememberMe ? AppColors.primary : Colors.transparent,
                  border: Border.all(
                    color: rememberMe ? AppColors.primary : AppColors.textSecondary,
                    width: 1.5,
                  ),
                ),
                child: rememberMe
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 8),
              Text(
                AppStrings.rememberMe,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // End: Forgot password? / نسيت كلمة المرور؟
        GestureDetector(
          onTap: onForgotPasswordTap,
          child: Text(
            AppStrings.forgotPassword,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
