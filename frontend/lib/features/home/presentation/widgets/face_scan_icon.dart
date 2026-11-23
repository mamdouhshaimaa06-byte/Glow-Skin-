import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈

class FaceScanIcon extends StatefulWidget {
  const FaceScanIcon({super.key, this.size = 96});

  final double size;

  @override
  State<FaceScanIcon> createState() => _FaceScanIconState();
}

class _FaceScanIconState extends State<FaceScanIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
      _c.value = 0.5;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(
          painter: _FacePainter(Curves.easeInOut.transform(_c.value)),
        ),
      ),
    );
  }
}

class _FacePainter extends CustomPainter {
  _FacePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Offset p(double x, double y) => Offset(s * x, s * y);

    // 👇 استخدمنا AppColors
    const hairColor = AppColors.faceHair;
    const skin = AppColors.faceSkin;

    // الدايرة الفاتحة اللي ورا الوش
    canvas.drawCircle(
      p(0.5, 0.5),
      s * 0.43,
      Paint()..color = AppColors.faceBgCircle,
    );

    // الشعر الخلفي (bob)
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        s * 0.27,
        s * 0.20,
        s * 0.73,
        s * 0.72,
        topLeft: Radius.circular(s * 0.23),
        topRight: Radius.circular(s * 0.23),
        bottomLeft: Radius.circular(s * 0.07),
        bottomRight: Radius.circular(s * 0.07),
      ),
      Paint()..color = hairColor,
    );

    // الوش
    canvas.drawOval(
      Rect.fromCenter(center: p(0.5, 0.53), width: s * 0.35, height: s * 0.41),
      Paint()..color = skin,
    );

    // الغرة
    final fringe = Path()
      ..moveTo(s * 0.32, s * 0.47)
      ..quadraticBezierTo(s * 0.33, s * 0.29, s * 0.50, s * 0.29)
      ..quadraticBezierTo(s * 0.67, s * 0.29, s * 0.68, s * 0.47)
      ..quadraticBezierTo(s * 0.58, s * 0.37, s * 0.50, s * 0.37)
      ..quadraticBezierTo(s * 0.42, s * 0.40, s * 0.32, s * 0.47)
      ..close();
    canvas.drawPath(fringe, Paint()..color = hairColor);

    // الخدود
    final blush = Paint()..color = AppColors.faceBlush;
    canvas.drawOval(
      Rect.fromCenter(center: p(0.40, 0.62), width: s * 0.07, height: s * 0.04),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(center: p(0.60, 0.62), width: s * 0.07, height: s * 0.04),
      blush,
    );

    // العيون (مقفولة)
    final eye = Paint()
      ..color = AppColors.homeInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.014
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: p(0.43, 0.54), width: s * 0.07, height: s * 0.05),
      0.15 * 3.1416,
      0.7 * 3.1416,
      false,
      eye,
    );
    canvas.drawArc(
      Rect.fromCenter(center: p(0.57, 0.54), width: s * 0.07, height: s * 0.05),
      0.15 * 3.1416,
      0.7 * 3.1416,
      false,
      eye,
    );

    // الابتسامة
    canvas.drawArc(
      Rect.fromCenter(center: p(0.50, 0.63), width: s * 0.10, height: s * 0.06),
      0.15 * 3.1416,
      0.7 * 3.1416,
      false,
      Paint()
        ..color = AppColors.brandPink
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.014
        ..strokeCap = StrokeCap.round,
    );

    // زوايا الكاميرا
    final corner = Paint()
      ..color = AppColors.brandPurple
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final m = s * 0.06;
    final l = s * 0.22;
    final e = s - m;
    final path = Path()
      ..moveTo(m, m + l)
      ..lineTo(m, m)
      ..lineTo(m + l, m)
      ..moveTo(e - l, m)
      ..lineTo(e, m)
      ..lineTo(e, m + l)
      ..moveTo(e, e - l)
      ..lineTo(e, e)
      ..lineTo(e - l, e)
      ..moveTo(m + l, e)
      ..lineTo(m, e)
      ..lineTo(m, e - l);
    canvas.drawPath(path, corner);

    // خط الـ scan
    final y = s * 0.28 + (s * 0.5) * t;
    canvas.drawLine(
      p(0.2, y / s),
      p(0.8, y / s),
      Paint()
        ..color = AppColors.faceScanLineGlow
        ..strokeWidth = s * 0.05
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawLine(
      p(0.2, y / s),
      p(0.8, y / s),
      Paint()
        ..color = AppColors
            .surface // 👈
        ..strokeWidth = s * 0.014
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_FacePainter old) => old.t != t;
}
