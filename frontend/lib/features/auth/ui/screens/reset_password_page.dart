import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/features/auth/logic/auth_controller.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';
import 'package:glow_skin/features/auth/ui/screens/password_updated_page.dart';
import 'package:glow_skin/features/auth/ui/widgets/auth_text_field.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';
import 'package:provider/provider.dart';

class ResetPasswordPage extends StatefulWidget {
  final String resetToken; // 👈 بدل email و code

  const ResetPasswordPage({super.key, required this.resetToken});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String _t(String key) =>
      AppStrings.get(key, context.read<LocaleProvider>().languageCode);

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  int get _strength {
    final p = _passwordController.text;
    if (p.isEmpty) return 0;
    var score = 0;
    if (p.length >= 8) score++;
    if (RegExp(r'[a-z]').hasMatch(p) && RegExp(r'[A-Z]').hasMatch(p)) score++;
    if (RegExp(r'\d').hasMatch(p)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) score++;
    return score == 0 ? 1 : score;
  }

  String get _strengthLabel => const [
    '',
    'strength_weak',
    'strength_fair',
    'strength_good',
    'strength_good', // ٣ مستويات بس: ضعيفة / متوسطة / جيدة
  ][_strength];

  Future<void> _reset() async {
    if (!_formKey.currentState!.validate()) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    // 👈 الباك الجديد بيستخدم reset_token مش email و code
    final result = await AuthController.resetPassword(
      resetToken: widget.resetToken,
      newPassword: _passwordController.text,
    );

    if (!mounted) return;
    Navigator.pop(context);

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t('password_reset_success')),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PasswordUpdatedPage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['error'] ?? _t('failed_reset_password')),
          backgroundColor: AppColors.error,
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
                        context.tr('create_new_password'),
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
                        context.tr('reset_password_subtitle'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color:
                              AppColors.titleDark, // 👈 بدل Color(0xFF212127)
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          AuthTextField(
                            label: context.tr('new_password'),
                            icon: Icons.lock_outline,
                            controller: _passwordController,
                            isPassword: true,
                            validator: (v) {
                              final value = v ?? '';
                              if (value.isEmpty) {
                                return _t('please_enter_password');
                              }
                              if (value.length < 8) {
                                return _t('use_at_least_8');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),
                          _StrengthBar(
                            strength: _strength,
                            label: context.tr(_strengthLabel),
                          ),
                          const SizedBox(height: 16),
                          AuthTextField(
                            label: context.tr('confirm_password'),
                            icon: Icons.lock_outline,
                            controller: _confirmController,
                            isPassword: true,
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return _t('please_confirm_password');
                              }
                              if (v != _passwordController.text) {
                                return _t('passwords_dont_match');
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    GradientButton(
                      label: context.tr('reset_password'),
                      onPressed: _reset,
                    ),
                    const Spacer(flex: 3),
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

/// Figma: خط واحد متدرج (أحمر ← برتقالي ← أخضر) بيتملي على قد قوة كلمة المرور،
/// وتحته "قوة كلمة المرور" ومستوى القوة بلونه.
/// Figma: خط واحد متدرج (أحمر ← برتقالي ← أخضر) بيتملي بالتدريج على قد قوة كلمة المرور
/// (ضعيفة = التلت، متوسطة = التلتين، جيدة = كله)، وتحته "قوة كلمة المرور" ومستوى القوة بلونه.
class _StrengthBar extends StatelessWidget {
  final int strength; // 0..4
  final String label;
  const _StrengthBar({required this.strength, required this.label});

  static const List<Color> _labelColors = [
    AppColors.strengthWeak, // 0 (فاضي)
    AppColors.strengthWeak, // ضعيفة
    AppColors.strengthFair, // متوسطة
    AppColors.strengthGood, // جيدة
  ];

  /// 0 فاضي، 1 ضعيفة، 2 متوسطة، 3 جيدة
  int get _level =>
      strength == 0 ? 0 : (strength <= 1 ? 1 : (strength == 2 ? 2 : 3));

  @override
  Widget build(BuildContext context) {
    final level = _level;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 6,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: ColoredBox(color: AppColors.strengthTrack),
                ),
                LayoutBuilder(
                  builder: (context, c) => TweenAnimationBuilder<double>(
                    tween: Tween(end: level / 3),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    // ClipRect بيقص الباقي، فالجزء المليان بس هو اللي يبان
                    builder: (context, value, _) => ClipRect(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: value,
                        // التدرج على عرض الخط كله: ضعيفة تبان حمرا، وكل ما تقوى يوصل للأخضر
                        child: Container(
                          width: c.maxWidth,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            gradient: AppColors.strengthGradient,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              context.tr('password_strength'),
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.subtitleGrey,
              ),
            ),
            const Spacer(),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: _labelColors[level],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
