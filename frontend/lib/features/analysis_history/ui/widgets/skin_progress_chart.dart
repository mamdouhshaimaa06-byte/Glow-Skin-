import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// نقطة في الرسم بنصوصها جاهزة بلغة التطبيق
class ChartPoint {
  const ChartPoint({required this.score, required this.xLabel, required this.bubble});

  final int score;

  /// تحت المحور: اليوم
  final String xLabel;

  /// فوق النقطة: "12 ديسمبر · 78 نقطة"
  final String bubble;
}

/// رسم تطوّر درجة البشرة (Figma: تطوّر نتيجة بشرتك)
class SkinProgressChart extends StatelessWidget {
  const SkinProgressChart({super.key, required this.points, required this.yLabels});

  /// من الأقدم للأحدث (آخر 6 بالكتير)
  final List<ChartPoint> points;

  /// 0, 25, 50, 75, 100 بلغة التطبيق
  final List<String> yLabels;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: CustomPaint(
        size: Size.infinite,
        painter: _ChartPainter(
          points,
          yLabels,
          Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(this.points, this.yLabels, this.rtl);

  final List<ChartPoint> points;
  final List<String> yLabels;
  final bool rtl;

  static const _left = 34.0, _right = 14.0, _top = 46.0, _bottom = 28.0;

  TextPainter _text(String s, double size, Color c, {FontWeight w = FontWeight.w500}) =>
      TextPainter(
        text: TextSpan(text: s, style: TextStyle(fontSize: size, color: c, fontWeight: w)),
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width - _left - _right;
    final h = size.height - _top - _bottom;
    double yOf(int score) => _top + h * (1 - score.clamp(0, 100) / 100);

    // خطوط الشبكة + أرقام المحور
    final grid = Paint()
      ..color = AppColors.dividerSoft
      ..strokeWidth = 1;
    for (var i = 0; i < yLabels.length; i++) {
      final y = _top + h * (1 - i / (yLabels.length - 1));
      canvas.drawLine(Offset(_left, y), Offset(_left + w, y), grid);
      final t = _text(yLabels[i], 10, AppColors.hint);
      t.paint(canvas, Offset(_left - t.width - 6, y - t.height / 2));
    }
    if (points.isEmpty) return;

    // الأحدث على الطرف اللي بتبدأ منه القراية (يمين في العربي)
    final n = points.length;
    double xOf(int i) {
      final f = n == 1 ? 0.5 : i / (n - 1);
      return _left + w * (rtl ? 1 - f : f);
    }

    final offsets = [for (var i = 0; i < n; i++) Offset(xOf(i), yOf(points[i].score))];

    // المساحة تحت الخط
    final area = Path()..moveTo(offsets.first.dx, _top + h);
    for (final o in offsets) {
      area.lineTo(o.dx, o.dy);
    }
    area
      ..lineTo(offsets.last.dx, _top + h)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.brandPurple.withValues(alpha: 0.22),
            AppColors.brandPink.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(_left, _top, w, h)),
    );

    // الخط
    final line = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (final o in offsets.skip(1)) {
      line.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [Color(0xFFED4880), Color(0xFF8B4CEF)],
        ).createShader(Rect.fromLTWH(_left, _top, w, h)),
    );

    for (var i = 0; i < n; i++) {
      final o = offsets[i];
      final last = i == n - 1;
      canvas.drawCircle(o, last ? 6 : 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(
        o,
        last ? 5 : 3.5,
        Paint()..color = last ? AppColors.brandPurple : AppColors.brandPink,
      );

      // اليوم تحت المحور
      final x = _text(points[i].xLabel, 11, last ? AppColors.titleDark : AppColors.hint,
          w: last ? FontWeight.w800 : FontWeight.w500);
      x.paint(canvas, Offset(o.dx - x.width / 2, _top + h + 8));

      // الفقاعة: كل نقطة تانية + الأخيرة (عشان النصوص ما تتزاحمش)
      if (last || (n - 1 - i).isEven) {
        final t = _text(points[i].bubble, 9.5, AppColors.titleDark, w: FontWeight.w700);
        final r = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(_bubbleX(o.dx, t.width, w), o.dy - 26),
            width: t.width + 12,
            height: t.height + 8,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(r, Paint()..color = Colors.white);
        canvas.drawRRect(
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = AppColors.dividerSoft,
        );
        t.paint(canvas, Offset(r.center.dx - t.width / 2, r.center.dy - t.height / 2));
      }
    }
  }

  /// الفقاعة ما تطلعش برّا الرسم
  double _bubbleX(double x, double textW, double w) {
    final lo = _left + textW / 2 + 6;
    final hi = _left + w - textW / 2 - 6;
    if (lo > hi) return _left + w / 2;
    return x < lo ? lo : (x > hi ? hi : x);
  }

  @override
  bool shouldRepaint(_ChartPainter old) => true;
}
