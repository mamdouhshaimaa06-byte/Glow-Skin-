import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// الدايرة اللي فيها درجة البشرة (من 100)
class ScoreCircle extends StatelessWidget {
  const ScoreCircle({
    super.key,
    required this.score,
    required this.label,
    this.size = 56,
    this.stroke = 6,
    this.caption,
  });

  final int score;

  /// الرقم مكتوب بلغة التطبيق
  final String label;
  final double size;
  final double stroke;

  /// "من 100" تحت الرقم (للدايرة الكبيرة)
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(score.clamp(0, 100) / 100, stroke),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: size * (caption == null ? 0.3 : 0.28),
                  fontWeight: FontWeight.w800,
                  color: AppColors.titleDark,
                  height: 1,
                ),
              ),
              if (caption != null)
                Text(
                  caption!,
                  style: TextStyle(fontSize: size * 0.09, color: AppColors.hint),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.stroke);

  final double value;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    canvas.drawArc(
      r,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = AppColors.bgPinkSoft,
    );
    canvas.drawArc(
      r,
      -math.pi / 2,
      2 * math.pi * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = const SweepGradient(
          colors: [Color(0xFFED4880), Color(0xFFDF4990)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}
