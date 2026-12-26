import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

class TwinkleStar extends StatefulWidget {
  const TwinkleStar({super.key, required this.size, this.phase = 0});

  final double size;

  /// بداية مختلفة لكل نجمة (من 0 لـ 1) عشان ما يلمعوش مع بعض
  final double phase;

  @override
  State<TwinkleStar> createState() => _TwinkleStarState();
}

class _TwinkleStarState extends State<TwinkleStar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
      value: widget.phase,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_c.value);
        return Opacity(
          opacity: 0.4 + 0.6 * t,
          child: Transform.scale(
            scale: 0.75 + 0.35 * t,
            child: Text(
              '✦',
              style: TextStyle(fontSize: widget.size, color: AppColors.accent),
            ),
          ),
        );
      },
    );
  }
}
