import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/widgets/app_background.dart';
import 'package:glow_skin/core/widgets/app_logo.dart';
import 'package:glow_skin/core/widgets/gradient_button.dart';
import 'package:glow_skin/features/auth/presentation/screens/login_page.dart';

class PasswordUpdatedPage extends StatelessWidget {
  const PasswordUpdatedPage({super.key});

  void _backToLogin(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      const AppLogo(fontSize: 26),
                      const Spacer(flex: 3),
                      Center(
                        child: Text(
                          context.tr('password_updated'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.titleDark, // 👈 من AppColors
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          context.tr('password_updated_desc'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color:
                                AppColors.titleDark, // 👈 بدل Color(0xFF212127)
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      GradientButton(
                        label: context.tr('back_to_login'),
                        onPressed: () => _backToLogin(context),
                      ),
                      const Spacer(flex: 4),
                      Center(
                        child: Text(
                          context.tr('private_tagline'),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.hint, // 👈 بدل Color(0xFF6B5F85)
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
