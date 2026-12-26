import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/features/preferences/logic/startup_navigator.dart';
import 'package:glow_skin/shared/widgets/app_background.dart'; // 👈 الخلفية الموحدة
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';

class OnboardingPageThree extends StatefulWidget {
  final VoidCallback? onSkip;
  final VoidCallback? onGetStarted;

  const OnboardingPageThree({super.key, this.onSkip, this.onGetStarted});

  @override
  State<OnboardingPageThree> createState() => _OnboardingPageThreeState();
}

class _OnboardingPageThreeState extends State<OnboardingPageThree>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _Timeline.totalMs),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await StartupNavigator.finishOnboarding();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/register', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    // 👇 استخدام AppBackground الموحد بدل الـ Container بـ gradient
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent, // 👈 شفاف عشان الخلفية تبان
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                _header(),
                const SizedBox(height: 16),
                Text(
                  context.tr('onb3_title'),
                  style: const TextStyle(
                    fontSize: 30,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.titleDark, // 👈 من AppColors
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: constraints.maxWidth,
                        child: AnimatedBuilder(
                          animation: _c,
                          builder: (_, __) =>
                              _ProgressCard(e: _c.value * _Timeline.totalMs),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Center(child: _Dots(index: 2, count: 3)),
                const SizedBox(height: 18),
                GradientButton(
                  // 👈 استخدمنا الزرار الموحد
                  label: context.tr('get_started'),
                  onPressed: _finish,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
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
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.titleDark, // 👈 من AppColors
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Timeline (مفيش تغيير هنا، بس تأكدي إنه موجود)
// ---------------------------------------------------------------------------
class _Timeline {
  _Timeline._();

  static const int leadMs = 400;
  static const int stepMs = 1100;
  static const int holdMs = 2600;
  static const int totalMs = leadMs + 5 * stepMs + holdMs;

  static const double fadeInMs = 300;
  static const double fadeOutMs = 450;

  static const List<int> sentenceWeeks = [0, 1, 2];

  static double arrival(int week) => (leadMs + week * stepMs).toDouble();

  static double progress(double e) {
    final x = (e - leadMs) / stepMs;
    if (x <= 0) return 0;
    if (x >= 5) return 5;
    final i = x.floor();
    final f = x - i;
    if (f < .3) return i.toDouble();
    return i + Curves.easeInOut.transform((f - .3) / .7);
  }

  static int currentWeek(double e) {
    var n = 1;
    for (var i = 0; i < 6; i++) {
      if (e >= arrival(i)) n = i + 1;
    }
    return n;
  }

  static double visibility(double e) {
    final fadeIn = (e / fadeInMs).clamp(0.0, 1.0);
    final fadeOut = ((totalMs - e) / fadeOutMs).clamp(0.0, 1.0);
    return math.min(fadeIn, fadeOut);
  }

  static double pop(double e, int week) {
    final since = e - arrival(week);
    if (since < 0 || since > 320) return 1;
    return 1 + .28 * math.sin(math.pi * since / 320);
  }

  static double reveal(double e, int sentence) {
    final since = e - arrival(sentenceWeeks[sentence]);
    return Curves.easeOut.transform((since / 450).clamp(0.0, 1.0));
  }
}

// ---------------------------------------------------------------------------
// ProgressCard (بيستخدم AppColors بس)
// ---------------------------------------------------------------------------
class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.e});

  final double e;

  @override
  Widget build(BuildContext context) {
    final p = _Timeline.progress(e);
    final vis = _Timeline.visibility(e);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.surface, // 👈 من AppColors
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowPurple, // 👈 من AppColors
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              context.tr('skin_progress'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.titleDark,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Opacity(
            opacity: vis,
            child: _GlowMeter(e: e, p: p),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('rough_skin'),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.hint,
                ),
              ),
              Text(
                context.tr('getting_better'),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandPink,
                ),
              ),
              Text(
                context.tr('glowing_skin'),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandPink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: AppColors.dividerSoft),
          const SizedBox(height: 16),
          Text(
            context.tr('weekly_checkins'),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppColors.titleDark,
            ),
          ),
          const SizedBox(height: 10),
          Opacity(
            opacity: vis,
            child: _CheckInStepper(e: e, p: p),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, thickness: 1, color: AppColors.dividerSoft),
          const SizedBox(height: 16),
          Text(
            context.tr('whats_getting_better'),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppColors.titleDark,
            ),
          ),
          const SizedBox(height: 10),
          _ImprovementRow(
            e: e,
            vis: vis,
            sentence: 0,
            bg: AppColors.bgSoftPurple,
            fg: AppColors.brandPurple,
            text: context.tr('fewer_blackheads'),
          ),
          _ImprovementRow(
            e: e,
            vis: vis,
            sentence: 1,
            bg: AppColors.bgSoftPink,
            fg: AppColors.brandPink,
            text: context.tr('fewer_breakouts'),
          ),
          _ImprovementRow(
            e: e,
            vis: vis,
            sentence: 2,
            bg: AppColors.bgSoftPurple,
            fg: AppColors.brandPurple,
            text: context.tr('lighter_dark_spots'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// GlowMeter (بيستخدم AppColors بس)
// ---------------------------------------------------------------------------
class _GlowMeter extends StatelessWidget {
  const _GlowMeter({required this.e, required this.p});

  final double e;
  final double p;

  static const double _startFrac = .20;
  static const double _endFrac = .80;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final weekLabel = context.tr('week_n');

    return SizedBox(
      height: 54,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final startX = w * _startFrac;
          final x = w * (_startFrac + (_endFrac - _startFrac) * p / 5);
          final week = _Timeline.currentWeek(e);
          const pillW = 62.0;
          final pillLeft = (x - pillW / 2).clamp(0.0, w - pillW);
          final pulse = 14 + 2 * math.sin(e * 2 * math.pi / 1400);

          return Transform.flip(
            flipX: rtl,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 30,
                  height: 14,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.timelineTrack,
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 30,
                  height: 14,
                  width: x,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.brandPurple,
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                ),
                Positioned(
                  left: startX - 10,
                  top: 27,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.brandPurple,
                        width: 3,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: x - pulse,
                  top: 37 - pulse,
                  child: Container(
                    width: pulse * 2,
                    height: pulse * 2,
                    decoration: BoxDecoration(
                      color: AppColors.brandPink.withValues(alpha: .2),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  left: x - 10,
                  top: 27,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppColors.brandPink,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 3),
                    ),
                  ),
                ),
                Positioned(
                  left: x - 4,
                  top: 19,
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: Container(
                      width: 8,
                      height: 8,
                      color: AppColors.titleDark,
                    ),
                  ),
                ),
                Positioned(
                  left: pillLeft,
                  top: 0,
                  width: pillW,
                  height: 24,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.titleDark,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Transform.flip(
                        flipX: rtl,
                        child: Text(
                          weekLabel.replaceAll('{n}', '$week'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.surface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CheckInStepper
// ---------------------------------------------------------------------------
class _CheckInStepper extends StatelessWidget {
  const _CheckInStepper({required this.e, required this.p});

  final double e;
  final double p;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final weekLabel = context.tr('week_n');

    return SizedBox(
      height: 54,
      child: LayoutBuilder(
        builder: (context, c) {
          final cell = c.maxWidth / 6;
          double cx(int i) => cell * (i + .5);
          final x0 = cx(0);
          final x5 = cx(5);
          final lineW = x5 - x0;
          final haloX = x0 + lineW * p / 5;
          final started = e >= _Timeline.arrival(0);

          return Transform.flip(
            flipX: rtl,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: x0,
                  top: 18,
                  width: lineW,
                  height: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.dotOff,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  left: x0,
                  top: 18,
                  width: lineW,
                  height: 4,
                  child: ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: p / 5,
                      child: Container(
                        width: lineW,
                        height: 4,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.brandPurple,
                              AppColors.brandPink,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (started)
                  Positioned(
                    left: haloX - 16,
                    top: 4,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.brandPink.withValues(alpha: .18),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                for (var i = 0; i < 6; i++)
                  Positioned(
                    left: cx(i) - 10,
                    top: 10,
                    child: Transform.scale(
                      scale: _Timeline.pop(e, i),
                      child: _Dot(
                        active: e >= _Timeline.arrival(i),
                        color: Color.lerp(
                          AppColors.brandPurple,
                          AppColors.brandPink,
                          i / 5,
                        )!,
                      ),
                    ),
                  ),
                for (var i = 0; i < 6; i++)
                  Positioned(
                    left: cx(i) - cell / 2,
                    width: cell,
                    top: 34,
                    child: Transform.flip(
                      flipX: rtl,
                      child: Text(
                        weekLabel.replaceAll('{n}', '${i + 1}'),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: i == 5
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: e >= _Timeline.arrival(i)
                              ? (i == 5
                                    ? AppColors.brandPink
                                    : AppColors.labelPurple)
                              : AppColors.labelOff,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active, required this.color});

  final bool active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: active ? color : AppColors.dotOff,
        shape: BoxShape.circle,
      ),
      child: active
          ? const Icon(Icons.check_rounded, size: 13, color: AppColors.surface)
          : null,
    );
  }
}

// ---------------------------------------------------------------------------
// ImprovementRow
// ---------------------------------------------------------------------------
class _ImprovementRow extends StatelessWidget {
  const _ImprovementRow({
    required this.e,
    required this.vis,
    required this.sentence,
    required this.bg,
    required this.fg,
    required this.text,
  });

  final double e;
  final double vis;
  final int sentence;
  final Color bg;
  final Color fg;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = _Timeline.reveal(e, sentence);

    return Opacity(
      opacity: t * vis,
      child: Transform.translate(
        offset: Offset(0, (1 - t) * 10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(Icons.check_rounded, size: 18, color: fg),
              ),
              const SizedBox(width: 14),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.titleDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dots
// ---------------------------------------------------------------------------
class _Dots extends StatelessWidget {
  final int index;
  final int count;

  const _Dots({required this.index, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 26 : 7,
          height: 7,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: active ? AppColors.primaryGradient : null,
            color: active ? null : AppColors.mutedLilac.withValues(alpha: .5),
          ),
        );
      }),
    );
  }
}
