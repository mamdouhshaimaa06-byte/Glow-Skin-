import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';

/// lib/features/splash/presentation/screens/splash_screen.dart
///
/// Splash screen (UI only). It does not know where to navigate next:
/// the caller decides (login, home, onboarding...) through [onFinished].
///
/// Animation order:
///   1. "Glowy" slides in from the left.
///   2. The girl fades in, slides from the right and pops into place,
///      then keeps floating gently.
///   3. "Skin" drops from above and bounces under "Glowy".
///   4. The progress pill fills, then [onFinished] is called.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2800),
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // حجم اللوجو في الـ Splash (من Figma)
  static const double _logoSize = 40;

  late final AnimationController _intro;
  late final AnimationController _float;
  late final AnimationController _progress;

  late final Animation<double> _girlFade;
  late final Animation<double> _girlSlide;
  late final Animation<double> _girlScale;
  late final Animation<double> _glowy;
  late final Animation<double> _skin;
  late final Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();

    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _girlFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(.30, .50, curve: Curves.easeOut),
    );
    _girlSlide = CurvedAnimation(
      parent: _intro,
      curve: const Interval(.30, .65, curve: Curves.easeOutCubic),
    );
    _girlScale = Tween<double>(begin: .85, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(.30, .70, curve: Curves.easeOutBack),
      ),
    );
    _glowy = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0, .30, curve: Curves.easeOutCubic),
    );
    _skin = CurvedAnimation(
      parent: _intro,
      curve: const Interval(.65, 1, curve: Curves.linear),
    );

    // gentle floating of the girl after she appears
    _float = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _floatAnim = CurvedAnimation(parent: _float, curve: Curves.easeInOut);

    _progress = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          widget.onFinished();
        }
      });

    _intro.forward();
    _progress.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    _float.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      glow: true, // الـ Splash فاضل باللون القديم
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: SizedBox(
                width: 250,
                height: 150,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // girl illustration
                    Positioned(
                      left: 118,
                      top: -6,
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_intro, _float]),
                        builder: (_, child) {
                          final dx = 28 * (1 - _girlSlide.value);
                          final dy = -5 * _floatAnim.value;
                          return Opacity(
                            opacity: _girlFade.value,
                            child: Transform.translate(
                              offset: Offset(dx, dy),
                              child: Transform.scale(
                                scale: _girlScale.value,
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: Image.asset(
                          'assets/images/glowy-girl.png',
                          width: 120,
                          height: 120,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),

                    // "Glowy": fades in while sliding from the left
                    Positioned(
                      left: 0,
                      top: 14,
                      child: AnimatedBuilder(
                        animation: _glowy,
                        builder: (_, child) => Opacity(
                          opacity: _glowy.value,
                          child: Transform.translate(
                            offset: Offset(-28 * (1 - _glowy.value), 0),
                            child: child,
                          ),
                        ),
                        child: const AppLogo.glowy(fontSize: _logoSize),
                      ),
                    ),

                    // "Skin": drops from above and bounces into place
                    Positioned(
                      left: 62,
                      top: 66,
                      child: AnimatedBuilder(
                        animation: _skin,
                        builder: (_, child) {
                          final t = _skin.value;
                          final y = -60 * (1 - Curves.bounceOut.transform(t));
                          return Opacity(
                            opacity: (t / .25).clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(0, y),
                              child: child,
                            ),
                          );
                        },
                        child: const AppLogo.skin(fontSize: _logoSize),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 72,
              child: Center(child: _ProgressPill(animation: _progress)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 6,
      decoration: BoxDecoration(
        color: AppColors.bgPurpleSoft, // 👈 بدل AppColors.lilac
        borderRadius: BorderRadius.circular(6),
      ),
      child: AnimatedBuilder(
        animation: animation,
        builder: (_, __) => Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: math.max(animation.value, 0.04),
            child: Container(
              decoration: BoxDecoration(
                gradient:
                    AppColors.primaryGradient, // 👈 بدل AppColors.brandGradient
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
