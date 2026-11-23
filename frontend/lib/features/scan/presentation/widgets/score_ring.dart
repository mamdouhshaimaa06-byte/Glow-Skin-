import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈

class ScoreRing extends StatelessWidget {
  const ScoreRing({super.key, required this.score, required this.label});
  final int score;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1300),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        return SizedBox(
          width: 200,
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface.withValues(alpha: 0.45), // 👈
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandPurple.withValues(
                        alpha: 0.18,
                      ), // 👈
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
              ),
              CustomPaint(
                size: const Size(200, 200),
                painter: _RingPainter(progress: t),
              ),
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.surface.withValues(alpha: 0.9), // 👈
                      AppColors.bgBase.withValues(alpha: 0.6), // 👈
                    ],
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${(score * t).round()}',
                        style: const TextStyle(
                          color: AppColors.scanInk, // 👈
                          fontSize: 56,
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8, left: 2),
                        child: Text(
                          '/100',
                          style: TextStyle(
                            color: AppColors.hint, // 👈
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.scanInk, // 👈
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress});
  final double progress;

  static const _stroke = 12.0;
  static const _sweep = 70 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 14;
    final rect = Rect.fromCircle(center: center, radius: radius);

    const angles = [-math.pi / 2, 0.0, math.pi / 2, math.pi];
    const colors = [
      AppColors.brandPink, // 👈
      AppColors.scanRingColor2, // 👈
      AppColors.brandPurple, // 👈
      AppColors.scanRingColor4, // 👈
    ];

    for (var i = 0; i < 4; i++) {
      final sweep = _sweep * progress;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = _stroke
        ..color = colors[i];
      canvas.drawArc(rect, angles[i] - sweep / 2, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}
