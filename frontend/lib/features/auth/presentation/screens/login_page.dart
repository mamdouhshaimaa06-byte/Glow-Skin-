import 'package:flutter/material.dart';
import 'package:glow_skin/core/services/google_auth_service.dart';
import 'package:glow_skin/core/widgets/gradient_button.dart';
import 'package:glow_skin/features/auth/presentation/screens/verify_code_page.dart';
import 'package:provider/provider.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/localization/locale_provider.dart';
import 'package:glow_skin/core/widgets/app_logo.dart';
import 'package:glow_skin/features/auth/presentation/screens/forget_page.dart';
import 'package:glow_skin/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:glow_skin/features/auth/presentation/widgets/google_logo.dart';
import 'package:glow_skin/core/services/api_service.dart';
import 'package:glow_skin/core/widgets/app_background.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String _t(String key) =>
      AppStrings.get(key, context.read<LocaleProvider>().languageCode);

  // في دالة _submit

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final result = await ApiService.login(
        email: _email.text.trim(),
        password: _password.text,
      );

      if (!mounted) return;
      Navigator.pop(context);

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t('welcome_back_toast')),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        // 👇 لو الإيميل مش متحقق، نروح لصفحة التحقق
        if (result['code'] == 'email_not_verified') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VerifyCodePage(
                email: _email.text.trim(),
                isRegistration: false, // 👈 مش registration، ده login
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['error'] ?? _t('login_failed')),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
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
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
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
                            const SizedBox(height: 16),

                            // 👇 اللوجو الموحد
                            const AppLogo(fontSize: 26),

                            const SizedBox(height: 28),
                            Text(
                              context.tr('login_title'),
                              style: const TextStyle(
                                fontSize: 32,
                                height: 1.25,
                                fontWeight: FontWeight.w700,
                                color: AppColors.titleDark, // 👈 من AppColors
                              ),
                            ),
                            const SizedBox(height: 8),

                            // 👇 لون صفحة التسجيل
                            Text(
                              context.tr('login_sub'),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors
                                    .titleDark, // 👈 بدل Color.fromARGB
                              ),
                            ),

                            const SizedBox(height: 28),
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
                            AuthTextField(
                              label: context.tr('password'),
                              hintText: context.tr('enter_password'),
                              icon: Icons.lock_outline,
                              controller: _password,
                              isPassword: true,
                              validator: (v) => (v == null || v.isEmpty)
                                  ? _t('password_required')
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ForgotPasswordPage(),
                                    ),
                                  );
                                },
                                child: Text(
                                  context.tr('forgot_password'),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors
                                        .brandPurple, // 👈 من AppColors
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            GradientButton(
                              label: context.tr('login'),
                              onPressed: _submit,
                            ),
                            const SizedBox(height: 26),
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
                            const SizedBox(height: 22),
                            _SocialButton(
                              label: context.tr('continue_google'),
                              leading: const GoogleLogo(size: 20),
                              onTap: _googleAuth,
                            ),

                            const Spacer(),

                            // 👇 "خاص. شخصي. دائماً لك" تحت الـ Spacer
                            Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.shield_outlined,
                                    size: 16,
                                    color: AppColors.hint, // 👈 من AppColors
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    context.tr('private_tagline'),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.hint, // 👈 من AppColors
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // 👇 "جديد هنا؟" في الآخر خالص
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 20,
                                bottom: 16,
                              ),
                              child: Center(
                                child: GestureDetector(
                                  onTap: () =>
                                      Navigator.pushNamed(context, '/register'),
                                  child: Text.rich(
                                    TextSpan(
                                      text: '${context.tr('new_here')} ',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            AppColors.hint, // 👈 من AppColors
                                      ),
                                      children: [
                                        TextSpan(
                                          text: context.tr('create_an_account'),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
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
                  fontSize: 14,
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
