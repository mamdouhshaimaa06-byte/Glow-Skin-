import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/features/auth/logic/auth_controller.dart';
import 'package:glow_skin/shared/widgets/app_background.dart'; // 👈 بدل GlowBackground
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';
import 'package:glow_skin/features/auth/ui/screens/verify_code_page.dart';
import 'package:glow_skin/features/auth/ui/widgets/auth_text_field.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';
import 'package:provider/provider.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _t(String key) =>
      AppStrings.get(key, context.read<LocaleProvider>().languageCode);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final result = await AuthController.forgotPassword(
      _emailController.text.trim(),
    );

    if (!mounted) return;
    Navigator.pop(context);

    if (result['success']) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VerifyCodePage(email: _emailController.text.trim()),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['error'] ?? _t('failed_send_code')),
          backgroundColor: AppColors.error, // 👈 من AppColors
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        // 👈 بدل GlowBackground
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // نفس مكان اللوجو في صفحة الدخول: تحت شريط الساعة والبطارية
                    SizedBox(height: MediaQuery.paddingOf(context).top + 16),
                    const AppLogo(fontSize: 26),
                    const Spacer(flex: 3),
                    Center(
                      child: Text(
                        context.tr('forgot_your_password'),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.titleDark, // 👈 من AppColors
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        context.tr('forgot_subtitle'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          // 👈 شلنا withValues
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.titleDark, // 👈 بدل Color.fromARGB
                        ),
                      ),
                    ),
                    const Spacer(flex: 3),
                    Form(
                      key: _formKey,
                      child: AuthTextField(
                        label: context.tr('email'),
                        hintText: context.tr('email_hint_example'),
                        icon: Icons.mail_outline,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          final value = v?.trim() ?? '';
                          if (value.isEmpty) {
                            return _t('enter_email_required');
                          }
                          if (!value.contains('@') || !value.contains('.')) {
                            return _t('valid_email');
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    GradientButton(
                      label: context.tr('send_code'),
                      onPressed: _sendCode,
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: Text(
                          context.tr('back_to_login'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor:
                              AppColors.brandPurple, // 👈 من AppColors
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.shield_outlined,
                            size: 16,
                            color: AppColors.hint, // 👈 بدل Color(0xFF6B5F85)
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.tr('private_tagline'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.hint, // 👈 بدل Color(0xFF6B5F85)
                            ),
                          ),
                        ],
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
    );
  }
}
