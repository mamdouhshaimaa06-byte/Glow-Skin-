import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:glow_skin/features/preferences/ui/onboarding/widgets/skin_progress_timeline.dart';

/// "Rough skin -> Glowing skin" bar with a marker that moves week by week.
class GlowMeter extends StatelessWidget {
  const GlowMeter({super.key, required this.e, required this.p});

  /// Time in ms inside the loop.
  final double e;

  /// Position along the weeks (0..5).
  final double p;

  static const double _startFrac = .20;
  static const double _endFrac = .80;

  @override
  Widget build(BuildContext context) {
    const purple = SkinProgressColors.purple;
    const pink = SkinProgressColors.pink;
    const dark = SkinProgressColors.dark;

    return SizedBox(
      height: 54,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final startX = w * _startFrac;
          final x = w * (_startFrac + (_endFrac - _startFrac) * p / 5);
          final week = SkinProgressTimeline.currentWeek(e);
          const pillW = 62.0;
          final pillLeft = (x - pillW / 2).clamp(0.0, w - pillW);
          final pulse = 14 + 2 * math.sin(e * 2 * math.pi / 1400);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              // track
              Positioned(
                left: 0,
                right: 0,
                top: 30,
                height: 14,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: SkinProgressColors.track,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
              // filled part
              Positioned(
                left: 0,
                top: 30,
                height: 14,
                width: x,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: purple,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
              // start marker (Week 1)
              Positioned(
                left: startX - 10,
                top: 27,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: purple, width: 3),
                  ),
                ),
              ),
              // moving marker (halo + dot)
              Positioned(
                left: x - pulse,
                top: 37 - pulse,
                child: Container(
                  width: pulse * 2,
                  height: pulse * 2,
                  decoration: BoxDecoration(
                    color: pink.withOpacity(.2),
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
                    color: pink,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
              ),
              // pointer + week label
              Positioned(
                left: x - 4,
                top: 19,
                child: Transform.rotate(
                  angle: math.pi / 4,
                  child: Container(width: 8, height: 8, color: dark),
                ),
              ),
              Positioned(
                left: pillLeft,
                top: 0,
                width: pillW,
                height: 24,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: dark,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      'Week $week',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
