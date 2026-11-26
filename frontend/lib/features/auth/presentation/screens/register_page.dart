import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/widgets/app_logo.dart';
import 'package:glow_skin/core/widgets/gradient_button.dart';
import 'package:glow_skin/core/widgets/app_background.dart'; // 👈 الخلفية الموحدة
import 'package:glow_skin/features/auth/presentation/screens/verify_code_page.dart';
import 'package:glow_skin/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:glow_skin/features/auth/presentation/widgets/google_logo.dart';
import 'package:glow_skin/core/services/api_service.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/localization/locale_provider.dart';
import 'package:provider/provider.dart';
import 'package:glow_skin/core/services/google_auth_service.dart';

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
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t('agree_required')),
          backgroundColor: AppColors.error, // 👈 من AppColors
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final result = await ApiService.register(
      username: _name.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['error'] ?? _t('something_wrong')),
          backgroundColor: AppColors.error, // 👈 من AppColors
        ),
      );
    }
  }

  Future<void> _googleAuth() async {
    final result = await GoogleAuthService.signIn(context);
    if (!mounted || result['cancelled'] == true) return;

    if (result['success'] == true) {
      final isNew = result['is_new_user'] == true;
      Navigator.pushReplacementNamed(context, isNew ? '/questions' : '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['error'] ?? 'Google sign-in failed'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  // ───────────── END LOGIC ─────────────

  @override
  Widget build(BuildContext context) {
    // 👇 استخدمنا AppBackground الموحد بدل الخلفية المحلية
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent, // 👈 شفاف عشان الخلفية تبان
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, child) => Opacity(
                        opacity: t,
                        child: Transform.translate(
                          offset: Offset(0, 16 * (1 - t)),
                          child: child,
                        ),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 12),

                            // 👇 اللوجو الموحد
                            const AppLogo(fontSize: 26),

                            const SizedBox(height: 20),

                            // ───── title ─────
                            Text(
                              context.tr('create_your_account'),
                              style: const TextStyle(
                                fontSize: 28,
                                height: 1.15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.titleDark, // 👈 من AppColors
                              ),
                            ),
                            const SizedBox(height: 6),

                            // ───── subtitle ─────
                            Text(
                              context.tr('start_routine_sub'),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors
                                    .titleDark, // 👈 بدل Color.fromARGB
                              ),
                            ),
                            const SizedBox(height: 18),

                            // ───── fields ─────
                            AuthTextField(
                              label: context.tr('full_name'),
                              hintText: context.tr('enter_name'),
                              icon: Icons.person_outline,
                              controller: _name,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? _t('enter_name')
                                  : null,
                            ),
                            const SizedBox(height: 10),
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
                            const SizedBox(height: 10),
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
                            const SizedBox(height: 10),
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
                            const SizedBox(height: 14),

                            // ───── terms checkbox ─────
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () =>
                                      setState(() => _agreed = !_agreed),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      gradient: _agreed
                                          ? AppColors
                                                .primaryGradient // 👈 من AppColors
                                          : null,
                                      border: _agreed
                                          ? null
                                          : Border.all(
                                              color: AppColors.mutedLilac,
                                              width: 1.5,
                                            ),
                                    ),
                                    child: _agreed
                                        ? const Icon(
                                            Icons.check,
                                            size: 15,
                                            color: AppColors
                                                .surface, // 👈 من AppColors
                                          )
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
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
                                          color: AppColors
                                              .titleDark, // 👈 بدل Colors.black
                                          fontWeight: FontWeight.w600,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: context.tr('terms_privacy'),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors
                                                  .brandPurple, // 👈 بدل Color(0xFF7C3AED)
                                            ),
                                          ),
                                        ],
                                      ),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        height: 1.4,
                                        color:
                                            AppColors.hint, // 👈 بدل _bodyText
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),

                            // ───── create account button ─────
                            GradientButton(
                              label: context.tr('register'),
                              onPressed: _submit,
                            ),
                            // ───── or continue with ─────
                            const SizedBox(height: 18),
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
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.hint, // 👈 بدل _bodyText
                                    ),
                                  ),
                                ),
                                Expanded(child: _line()),
                              ],
                            ),

                            // ───── google button ─────
                            const SizedBox(height: 18),
                            _SocialButton(
                              label: context.tr('continue_google'),
                              leading: const GoogleLogo(size: 20),
                              onTap: _googleAuth,
                            ),

                            const Spacer(),

                            // ───── already have an account ─────
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 12,
                                bottom: 10,
                              ),
                              child: Center(
                                child: GestureDetector(
                                  onTap: () =>
                                      Navigator.pushNamed(context, '/login'),
                                  child: Text.rich(
                                    TextSpan(
                                      text:
                                          '${context.tr('already_have_account')} ',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors
                                            .labelPurple, // 👈 من AppColors
                                      ),
                                      children: [
                                        TextSpan(
                                          text: context.tr('login'),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: AppColors
                                                .brandPurple, // 👈 من AppColors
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
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _line() =>
      Container(height: 1, color: AppColors.mutedLilac.withValues(alpha: 0.6));
}

// ✅ نفس تصميم Login بالظبط
class _SocialButton extends StatelessWidget {
  final String label;
  final Widget leading;
  final VoidCallback onTap;

  const _SocialButton({
    required this.label,
    required this.leading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.socialBtnBg1, // 👈 من AppColors
            AppColors.socialBtnBg2, // 👈 من AppColors
          ],
        ),
        border: Border.all(
          color: AppColors.socialBtnBorder,
          width: 1.2,
        ), // 👈 من AppColors
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPurple.withValues(
              alpha: 0.10,
            ), // 👈 بدل Color(0xFF8B4CEF)
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              leading,
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter', // 👈 خط Inter
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.titleDark, // 👈 من AppColors
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
