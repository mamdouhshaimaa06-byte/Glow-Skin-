import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// نقطة واحدة في رسم "تطور نتيجتك"
class ChartPoint {
  const ChartPoint({
    required this.score,
    required this.day,
    required this.month,
    required this.year,
  });

  final int score;

  /// بلغة التطبيق: "٣" / "أكتوبر" / "٢٠٢٦"
  final String day;
  final String month;
  final String year;
}

/// Figma (صفحة التقدم 7): رسم الدرجات من ٠ لـ ١٠٠.
/// - الأقدم في أول السطر (يمين في العربي) والأحدث بعده.
/// - آخر نقطة عليها رقمها في مربع بنفسجي، وخط متقطع لتحت، وتاريخها كامل.
/// - لو نقطة واحدة بس بتظهر فقاعة "هذه بداية رحلتك".
class SkinProgressChart extends StatelessWidget {
  const SkinProgressChart({
    super.key,
    required this.points,
    required this.yLabels,
    required this.scoreLabel,
    this.bubbleTitle,
    this.bubbleText,
  });

  /// من الأقدم للأحدث
  final List<ChartPoint> points;

  /// ٠، ٢٥، ٥٠، ٧٥، ١٠٠ بلغة التطبيق
  final List<String> yLabels;

  /// رقم آخر نقطة بلغة التطبيق (اللي في المربع البنفسجي)
  final String scoreLabel;

  /// فقاعة النقطة الواحدة
  final String? bubbleTitle;
  final String? bubbleText;

  static const double _gridHeight = 144; // ٤ مسافات × ٣٦
  static const double _datesHeight = 62;
  static const double _edge = 28; // بعد أول وآخر نقطة عن طرف الرسم
  static const double _labelsWidth = 16;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return SizedBox(
      height: _gridHeight + _datesHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // أرقام المحور (في أول السطر)
          SizedBox(
            width: _labelsWidth,
            height: _gridHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < yLabels.length; i++)
                  Positioned(
                    left: -6,
                    right: -6,
                    top:
                        _gridHeight -
                        i * (_gridHeight / (yLabels.length - 1)) -
                        7,
                    child: Text(
                      yLabels[i],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.historyMuted,
                        height: 1.3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                final n = points.length;
                // المكان من أول السطر، وبعدين بنقلبه لو عربي
                double xOf(int i) {
                  final fromStart = n == 1
                      ? _edge
                      : _edge + i * (w - 2 * _edge) / (n - 1);
                  return rtl ? w - fromStart : fromStart;
                }

                double yOf(int score) =>
                    _gridHeight * (1 - score.clamp(0, 100) / 100);

                final xs = [for (var i = 0; i < n; i++) xOf(i)];
                final lastX = xs.last;
                final lastY = yOf(points.last.score);
                final dateWidth = n == 1
                    ? 64.0
                    : ((w - 2 * _edge) / (n - 1)).clamp(36.0, 64.0).toDouble();
                // لو الدرجة عالية المربع بيتحط تحت النقطة عشان ما يطلعش برا الرسم
                final badgeBelow = points.last.score > 80;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _ChartPainter(
                          xs: xs,
                          ys: [for (final p in points) yOf(p.score)],
                          gridHeight: _gridHeight,
                          steps: yLabels.length - 1,
                        ),
                      ),
                    ),

                    // فقاعة "هذه بداية رحلتك"
                    if (n == 1 && bubbleTitle != null)
                      PositionedDirectional(
                        end: 0,
                        top: 28,
                        width: (w - 2 * _edge - 24)
                            .clamp(120.0, 196.0)
                            .toDouble(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.progressIconBg,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            children: [
                              Text(
                                bubbleTitle!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.historyInk,
                                ),
                              ),
                              if (bubbleText != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  bubbleText!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.profileText,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                    // رقم آخر نقطة
                    Positioned(
                      left: lastX - 21,
                      top: badgeBelow ? lastY + 17 : lastY - 17 - 28,
                      child: Container(
                        width: 42,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.historyAccent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          scoreLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    // التواريخ تحت كل نقطة
                    for (var i = 0; i < n; i++)
                      Positioned(
                        left: xs[i] - dateWidth / 2,
                        width: dateWidth,
                        top: _gridHeight + 14,
                        child: _DateLabel(point: points[i], latest: i == n - 1),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DateLabel extends StatelessWidget {
  const _DateLabel({required this.point, required this.latest});

  final ChartPoint point;
  final bool latest;

  @override
  Widget build(BuildContext context) {
    final color = latest ? AppColors.historyAccent : AppColors.historyMuted;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            point.day,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.2,
            ),
          ),
          Text(
            point.month,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
              height: 1.25,
            ),
          ),
          if (latest)
            Text(
              point.year,
              style: TextStyle(fontSize: 9.5, color: color, height: 1.3),
            ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.xs,
    required this.ys,
    required this.gridHeight,
    required this.steps,
  });

  final List<double> xs;
  final List<double> ys;
  final double gridHeight;
  final int steps;

  @override
  void paint(Canvas canvas, Size size) {
    // خطوط الرسم، وخط الصفر أغمق شوية
    for (var i = 0; i <= steps; i++) {
      final y = gridHeight * i / steps;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = i == steps ? AppColors.chartAxis : AppColors.chartGrid
          ..strokeWidth = 1,
      );
    }
    if (xs.isEmpty) return;

    // الخط اللي بيوصل النقط
    if (xs.length > 1) {
      final path = Path()..moveTo(xs.first, ys.first);
      for (var i = 1; i < xs.length; i++) {
        path.lineTo(xs[i], ys[i]);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.historyAccent,
      );
    }

    // النقط القديمة
    for (var i = 0; i < xs.length - 1; i++) {
      final o = Offset(xs[i], ys[i]);
      canvas.drawCircle(o, 5, Paint()..color = Colors.white);
      canvas.drawCircle(
        o,
        5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.historyAccent,
      );
    }

    // آخر نقطة: خط متقطع لتحت + هالة
    final last = Offset(xs.last, ys.last);
    final dash = Paint()
      ..color = AppColors.historyAccent
      ..strokeWidth = 1.2;
    for (var y = last.dy + 10; y < gridHeight - 1; y += 4.2) {
      canvas.drawLine(
        Offset(last.dx, y),
        Offset(last.dx, math.min(y + 1.6, gridHeight - 1)),
        dash,
      );
    }
    canvas.drawCircle(
      last,
      12,
      Paint()..color = AppColors.historyAccent.withValues(alpha: 0.15),
    );
    canvas.drawCircle(last, 7.5, Paint()..color = Colors.white);
    canvas.drawCircle(last, 4.6, Paint()..color = AppColors.historyAccent);
  }

  @override
  bool shouldRepaint(_ChartPainter old) => old.xs != xs || old.ys != ys;
}
