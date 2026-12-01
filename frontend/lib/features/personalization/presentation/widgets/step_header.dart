import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';

/// زرار الرجوع + شريط الخطوات. في العربي الزرار يمين وأول خطوة جنبه.
class StepHeader extends StatelessWidget {
  const StepHeader({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.backLabel,
    required this.onBack,
    this.skipLabel,
    this.onSkip,
  });

  /// بيبدأ من 1.
  final int currentStep;
  final int totalSteps;
  final String backLabel;
  final VoidCallback onBack;
  final String? skipLabel;

  /// null = زرار التخطي مش ظاهر.
  final VoidCallback? onSkip;

  static const double _buttonSize = 46;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Row(
      children: [
        Semantics(
          button: true,
          label: backLabel,
          child: Material(
            color: AppColors.surface,
            shape: const CircleBorder(),
            elevation: 3,
            shadowColor: AppColors.shadowPurple,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: SizedBox.square(
                dimension: _buttonSize,
                child: Icon(
                  isRtl
                      ? Icons.chevron_right_rounded
                      : Icons.chevron_left_rounded,
                  // نثبّت الاتجاه عشان Flutter ميقلبش الأيقونة تاني
                  textDirection: TextDirection.ltr,
                  color: AppColors.titleDark,
                  size: 30,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Row(
            children: [
              for (var step = 1; step <= totalSteps; step++) ...[
                if (step > 1) const SizedBox(width: 8),
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 6,
                    decoration: BoxDecoration(
                      color: step <= currentStep
                          ? AppColors.accentMauve
                          : AppColors.fieldFill,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (onSkip != null && skipLabel != null) ...[
          const SizedBox(width: 8),
          TextButton(
            onPressed: onSkip,
            child: Text(
              skipLabel!,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ] else
          // مساحة فاضية في الناحية التانية زي Figma
          const SizedBox(width: 36),
      ],
    );
  }
}
