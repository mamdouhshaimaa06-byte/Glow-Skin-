import 'package:flutter/material.dart';
import 'package:glow_skin/features/preferences/logic/startup_navigator.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';

/// زرار "تخطي" الموحد لكل صفحات البداية (نفس شكل الصفحة التانية في Figma).
/// بيسجّل إن الـ onboarding خلص (Logic) وبعدين يروح على التسجيل.
class OnboardingSkipButton extends StatelessWidget {
  const OnboardingSkipButton({super.key});

  Future<void> _skip(BuildContext context) async {
    await StartupNavigator.finishOnboarding();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.register,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _skip(context),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Text(
          context.tr('skip'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1920),
          ),
        ),
      ),
    );
  }
}
