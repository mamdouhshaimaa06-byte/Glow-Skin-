import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:glow_skin/features/auth/ui/screens/verify_code_page.dart';
import 'package:glow_skin/features/auth/ui/widgets/auth_text_field.dart';
import 'package:glow_skin/features/auth/ui/widgets/birthdate_field.dart';
import 'package:glow_skin/features/auth/ui/widgets/gender_selector.dart';
import 'package:glow_skin/features/auth/ui/widgets/google_logo.dart';
import 'package:glow_skin/features/auth/ui/widgets/social_button.dart';
import 'package:glow_skin/features/auth/logic/auth_controller.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';
import 'package:provider/provider.dart';
import 'package:glow_skin/features/auth/ui/widgets/google_sign_in_flow.dart';

/// صفحة "إنشاء حساب" (Figma: 05_إنشاء_حساب_1).
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  DateTime? _birthdate;
  String? _gender; // 'female' | 'male'
  bool _agreed = false;

  String _t(String key) =>
      AppStrings.get(key, context.read<LocaleProvider>().languageCode);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  // ───────────── LOGIC ─────────────
  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreed) {
      _showError(_t('agree_required'));
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final result = await AuthController.register(
      name: _name.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      birthdate: _birthdate!,
      gender: _gender!,
      acceptedPrivacyPolicy: _agreed,
    );

    if (!mounted) return;
    Navigator.pop(context);

    if (result['success']) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              VerifyCodePage(email: _email.text.trim(), isRegistration: true),
        ),
      );
    } else {
      _showError(result['error'] ?? _t('something_wrong'));
    }
  }

  Future<void> _googleAuth() async {
    final result = await signInWithGoogle(context);
    if (!mounted || result['cancelled'] == true) return;

    if (result['success'] == true) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      _showError(result['error'] ?? 'Google sign-in failed');
    }
  }
  // ───────────── END LOGIC ─────────────

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),
                          const AppLogo(fontSize: 26),
                          const SizedBox(height: 14),

                          // ───── العنوان ─────
                          Text(
                            context.tr('create_your_account'),
                            style: const TextStyle(
                              fontSize: 28,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.titleDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.tr('start_routine_sub'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.subtitleGrey,
                            ),
                          ),
                          const SizedBox(height: 22),

                          // ───── الحقول ─────
                          AuthTextField(
                            label: context.tr('full_name'),
                            hintText: context.tr('enter_name'),
                            icon: Icons.person_outline,
                            controller: _name,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? _t('enter_name')
                                : null,
                          ),
                          const SizedBox(height: 14),
                          AuthTextField(
                            label: context.tr('email'),
                            hintText: context.tr('enter_email'),
                            icon: Icons.mail_outline,
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) => (v == null || !v.contains('@'))
                                ? _t('valid_email')
                                : null,
                          ),
                          const SizedBox(height: 14),

                          // ───── تاريخ الميلاد + النوع ─────
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: BirthdateField(
                                  label: context.tr('birthdate'),
                                  hint: context.tr('pick_birthdate'),
                                  requiredMessage: _t('birthdate_required'),
                                  onChanged: (d) => _birthdate = d,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: GenderSelector(
                                  label: context.tr('gender'),
                                  requiredMessage: _t('gender_required'),
                                  onChanged: (g) => _gender = g,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          AuthTextField(
                            label: context.tr('password'),
                            hintText: context.tr('enter_password'),
                            icon: Icons.lock_outline,
                            controller: _password,
                            isPassword: true,
                            validator: (v) => (v == null || v.length < 8)
                                ? _t('at_least_8')
                                : null,
                          ),
                          const SizedBox(height: 14),
                          AuthTextField(
                            label: context.tr('confirm_password'),
                            hintText: context.tr('confirm_password_hint'),
                            icon: Icons.lock_outline,
                            controller: _confirm,
                            isPassword: true,
                            validator: (v) => v != _password.text
                                ? _t('passwords_dont_match')
                                : null,
                          ),
                          const SizedBox(height: 16),

                          // ───── الموافقة على الشروط ─────
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => setState(() => _agreed = !_agreed),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    gradient: _agreed
                                        ? AppColors.primaryGradient
                                        : null,
                                    border: _agreed
                                        ? null
                                        : Border.all(
                                            color: AppColors.fieldIcon,
                                            width: 1.4,
                                          ),
                                  ),
                                  child: _agreed
                                      ? const Icon(
                                          Icons.check,
                                          size: 13,
                                          color: AppColors.surface,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    '/privacy-policy',
                                  ),
                                  child: Text.rich(
                                    TextSpan(
                                      text: context.tr('agree_terms'),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.fieldText,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: context.tr('terms_privacy'),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.accentViolet,
                                          ),
                                        ),
                                      ],
                                    ),
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // ───── زرار إنشاء حساب ─────
                          GradientButton(
                            label: context.tr('register'),
                            height: 52,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 16),

                          // ───── أو تابع باستخدام ─────
                          Row(
                            children: [
                              Expanded(child: _line()),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Text(
                                  context.tr('or_continue'),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.subtitleGrey,
                                  ),
                                ),
                              ),
                              Expanded(child: _line()),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // ───── Google ─────
                          SocialButton(
                            label: context.tr('continue_google'),
                            leading: const GoogleLogo(size: 18),
                            onTap: _googleAuth,
                          ),

                          const Spacer(),

                          // ───── لديك حساب بالفعل؟ ─────
                          Padding(
                            padding: const EdgeInsets.only(top: 20, bottom: 12),
                            child: Center(
                              child: GestureDetector(
                                onTap: () =>
                                    Navigator.pushNamed(context, '/login'),
                                child: Text.rich(
                                  TextSpan(
                                    text:
                                        '${context.tr('already_have_account')} ',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.subtitleGrey,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: context.tr('login'),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.accentViolet,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _line() => Container(height: 1.2, color: AppColors.fieldBorder);
}
