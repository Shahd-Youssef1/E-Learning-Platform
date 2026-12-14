import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';

class WeeklyActivityChart extends StatelessWidget {
  final String totalHours;
  final List<double> dayValues; // 7 values between 0.0 and 1.0

  const WeeklyActivityChart({
    super.key,
    this.totalHours = '0 ساعة',
    this.dayValues = const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
  });

  static const List<String> dayLabels = ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'نشاطك هذا الأسبوع',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              totalHours,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: SizedBox(
            height: 130,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final heightFactor = index < dayValues.length ? dayValues[index] : 0.0;
                final isZero = heightFactor <= 0.0;
                final label = dayLabels[index];

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 26,
                      height: isZero ? 6 : (85 * heightFactor.clamp(0.12, 1.0)),
                      decoration: BoxDecoration(
                        color: isZero ? Colors.white12 : null,
                        gradient: isZero
                            ? null
                            : const LinearGradient(
                                colors: [
                                  Color(0xFFE9D5FF),
                                  AppColors.primary,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}
