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
    this.trackColor = AppColors.bgPinkSoft,
    this.color,
    this.fontSize,
  });

  final int score;

  /// الرقم مكتوب بلغة التطبيق
  final String label;
  final double size;
  final double stroke;

  /// "من 100" تحت الرقم (للدايرة الكبيرة)
  final String? caption;

  /// خلفية الدايرة
  final Color trackColor;

  /// لون واحد للجزء المليان (لو null بيبقى تدرّج وردي زي الأول)
  final Color? color;

  /// حجم الرقم (لو null بيتحسب من الـ size)
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          score.clamp(0, 100) / 100,
          stroke,
          trackColor,
          color,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: fontSize ?? size * (caption == null ? 0.3 : 0.28),
                  fontWeight: FontWeight.w800,
                  color: AppColors.titleDark,
                  height: 1,
                ),
              ),
              if (caption != null)
                Text(
                  caption!,
                  style: TextStyle(
                    fontSize: size * 0.09,
                    color: AppColors.hint,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.stroke, this.track, this.color);

  final double value;
  final double stroke;
  final Color track;
  final Color? color;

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
        ..color = track,
    );
    final fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    if (color != null) {
      fill.color = color!;
    } else {
      fill.shader = const SweepGradient(
        colors: [AppColors.scoreRing, AppColors.btnPink],
      ).createShader(rect);
    }
    canvas.drawArc(r, -math.pi / 2, 2 * math.pi * value, false, fill);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.track != track || old.color != color;
}
