import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/features/auth/logic/auth_controller.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';
import 'package:glow_skin/features/auth/ui/screens/reset_password_page.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';
import 'package:provider/provider.dart';

class VerifyCodePage extends StatefulWidget {
  final String email;
  final bool isRegistration;

  const VerifyCodePage({
    super.key,
    required this.email,
    this.isRegistration = false,
  });

  @override
  State<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage> {
  static const int _length = 6;
  static const int _resendSeconds = 120;

  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _seconds = _resendSeconds;
  bool _isLoading = false;

  String _t(String key) =>
      AppStrings.get(key, context.read<LocaleProvider>().languageCode);

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
    _focus.addListener(() => setState(() {}));
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 1) {
        t.cancel();
      }
      setState(() => _seconds--);
    });
  }

  String get _timeText {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _resend() async {
    setState(() => _isLoading = true);

    final Map<String, dynamic> result;
    if (widget.isRegistration) {
      // للـ Registration: نستخدم resend-code
      result = await AuthController.resendCode(
        email: widget.email,
        purpose: 'verify_email',
      );
    } else {
      // للـ Reset: نستخدم resend-code كمان (purpose: reset_password)
      result = await AuthController.resendCode(
        email: widget.email,
        purpose: 'reset_password',
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      _controller.clear();
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t('new_code_sent')),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      final retryAfter = result['retry_after'];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            retryAfter != null
                ? 'Please wait ${retryAfter}s'
                : (result['error'] ?? _t('failed_to_resend')),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _verify() async {
    if (_seconds <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t('code_expired')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_isLoading || _controller.text.length != _length) return;
    setState(() => _isLoading = true);

    final code = _controller.text.trim();

    if (widget.isRegistration) {
      // تحقق من الإيميل (Registration)
      final result = await AuthController.verifyEmail(
        email: widget.email,
        code: code,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t('account_created')),
            backgroundColor: AppColors.success,
          ),
        );
        // الباك بيرجع access_token، فمحتاجين نحفظه ونروح للـ questions
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['error'] ?? _t('verification_failed')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } else {
      // تحقق من كود إعادة التعيين (Reset)
      final result = await AuthController.verifyResetCode(
        email: widget.email,
        code: code,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result['success']) {
        final resetToken = result['data']['reset_token'];
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResetPasswordPage(resetToken: resetToken),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['error'] ?? _t('verification_failed')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    final activeIndex = code.length.clamp(0, _length - 1);
    final isExpired = _seconds <= 0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AppBackground(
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
                        context.tr('check_your_email'),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.titleDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: context.tr('we_sent_code_to')),
                            TextSpan(
                              text: widget.email,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.titleDark,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.titleDark,
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    SizedBox(
                      height: 58,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Row(
                              children: List.generate(_length * 2 - 1, (i) {
                                if (i.isOdd) return const SizedBox(width: 10);
                                final index = i ~/ 2;
                                return Expanded(
                                  child: _CodeBox(
                                    char: index < code.length
                                        ? code[index]
                                        : '',
                                    active:
                                        _focus.hasFocus && index == activeIndex,
                                  ),
                                );
                              }),
                            ),
                            Positioned.fill(
                              child: Opacity(
                                opacity: 0.01,
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: TextField(
                                    controller: _controller,
                                    focusNode: _focus,
                                    autofocus: true,
                                    keyboardType: TextInputType.number,
                                    autofillHints: const [
                                      AutofillHints.oneTimeCode,
                                    ],
                                    maxLength: _length,
                                    enableInteractiveSelection: false,
                                    enabled: !isExpired,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: const InputDecoration(
                                      counterText: '',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    style: const TextStyle(
                                      color: Colors.transparent,
                                      fontSize: 1,
                                    ),
                                    onChanged: (v) {
                                      if (v.length == _length) _verify();
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: _seconds > 0
                          ? Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(text: context.tr('resend_code_in')),
                                  TextSpan(
                                    text: _timeText,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandPurple,
                                    ),
                                  ),
                                ],
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.hint,
                              ),
                            )
                          : GestureDetector(
                              onTap: _isLoading ? null : _resend,
                              child: Text(
                                _isLoading
                                    ? context.tr('sending')
                                    : context.tr('resend_code'),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandPurple,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(height: 32),
                    GradientButton(
                      label: context.tr('verify'),
                      onPressed: _verify,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: context.tr('wrong_email'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.hint,
                              ),
                            ),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Text(
                                  context.tr('change_it'),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandPurple,
                                  ),
                                ),
                              ),
                            ),
                          ],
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
                            color: AppColors.hint,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.tr('private_tagline'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.hint,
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

class _CodeBox extends StatelessWidget {
  final String char;
  final bool active;
  const _CodeBox({required this.char, required this.active});

  static const double _border = 2;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 58,
      padding: const EdgeInsets.all(_border),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: active ? AppColors.primaryGradient : null, // 👈 من AppColors
        boxShadow: [
          BoxShadow(
            color: AppColors.accentMauve.withValues(
              alpha: active ? 0.25 : 0.12,
            ),
            blurRadius: active ? 12 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16 - _border),
          color: active || char.isNotEmpty
              ? AppColors
                    .surface // 👈 من AppColors
              : AppColors.surface.withValues(alpha: 0.6), // 👈 من AppColors
        ),
        child: char.isNotEmpty
            ? Text(
                char,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.titleDark, // 👈 من AppColors
                ),
              )
            : active
            ? const _Cursor()
            : null,
      ),
    );
  }
}

class _Cursor extends StatefulWidget {
  const _Cursor();

  @override
  State<_Cursor> createState() => _CursorState();
}

class _CursorState extends State<_Cursor> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _c,
      child: Container(width: 2, height: 24, color: AppColors.brandPurple),
    );
  }
}
