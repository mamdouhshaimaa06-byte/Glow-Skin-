import 'dart:math' as math;
import 'package:flutter/material.dart';

class GoogleLogo extends StatelessWidget {
  final double size;
  const GoogleLogo({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _GoogleLogoPainter());
  }
}

class _GoogleLogoPainter extends CustomPainter {
  static const _red = Color(0xFFEA4335);
  static const _yellow = Color(0xFFFBBC05);
  static const _green = Color(0xFF34A853);
  static const _blue = Color(0xFF4285F4);

  double _rad(double deg) => deg * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.2;
    final center = Offset(s / 2, s / 2);
    final r = s / 2 - stroke / 2;
    final rect = Rect.fromCircle(center: center, radius: r);

    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    // الزوايا بالدرجات: 0 = ناحية اليمين، والاتجاه مع عقارب الساعة
    canvas.drawArc(rect, _rad(200), _rad(115), false, p(_red));
    canvas.drawArc(rect, _rad(120), _rad(80), false, p(_yellow));
    canvas.drawArc(rect, _rad(40), _rad(80), false, p(_green));
    canvas.drawArc(rect, _rad(0), _rad(40), false, p(_blue));

    // الشرطة الزرقاء الأفقية
    canvas.drawRect(
      Rect.fromLTRB(
        center.dx,
        center.dy - stroke / 2,
        center.dx + r + stroke / 2,
        center.dy + stroke / 2,
      ),
      Paint()..color = _blue,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
