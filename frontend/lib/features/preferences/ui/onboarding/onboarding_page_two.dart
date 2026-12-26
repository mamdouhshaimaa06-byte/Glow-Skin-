import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart'; // 👈 ضفنا الاستيراد
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/features/preferences/logic/startup_navigator.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/fade_slide_in.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/page_dots.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/product_shelf_card.dart';

class OnboardingPageTwo extends StatelessWidget {
  const OnboardingPageTwo({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // اللوجو الموحد من الـ Core
                    const AppLogo(fontSize: 26),
                    TextButton(
                      onPressed: () async {
                        await StartupNavigator.finishOnboarding();
                        if (!context.mounted) return;
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/register',
                          (route) => false,
                        );
                      },
                      child: Text(
                        context.tr('skip'),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.titleDark, // 👈 لون من AppColors
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const ProductShelfCard(),
                const SizedBox(height: 28),

                // العنوان
                FadeSlideIn(
                  delay: const Duration(milliseconds: 700),
                  child: Text(
                    context.tr('onb2_title'),
                    style: const TextStyle(
                      fontSize: 34,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: AppColors.titleDark, // 👈 لون من AppColors
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // الوصف (اسم التطبيق بتدرج)
                FadeSlideIn(
                  delay: const Duration(milliseconds: 850),
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: AppColors.hint.withValues(
                          alpha: 0.9,
                        ), // 👈 لون من AppColors
                      ),
                      children: [
                        TextSpan(text: context.tr('onb2_desc_before')),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.baseline,
                          baseline: TextBaseline.alphabetic,
                          child: const AppLogo(fontSize: 16),
                        ),
                        TextSpan(text: context.tr('onb2_desc_after')),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // المؤشر والزر
                FadeSlideIn(
                  delay: const Duration(milliseconds: 1000),
                  child: Column(
                    children: [
                      const PageDots(current: 1),
                      const SizedBox(height: 20),
                      GradientButton(
                        label: context.tr('next'),
                        onPressed: () {
                          Navigator.pushNamed(context, '/onboarding3');
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
