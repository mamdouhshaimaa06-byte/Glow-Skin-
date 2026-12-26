import 'package:flutter/material.dart';

/// شبكة الوش فوق صورة البداية (Figma: 00 البداية 1 - اعرف بشرتك).
/// النقط والخطوط بإحداثيات الـ frame نفسه (390 عرض)، فالـ painter
/// لازم يترسم على الـ frame كله، مش على الصورة لوحدها.
class FaceMeshPainter extends CustomPainter {
  const FaceMeshPainter();

  static const List<Offset> _pts = [
    Offset(194.9, 226.2), // 0 top
    Offset(137.5, 253.2), // 1 forehead left
    Offset(252.5, 253.2), // 2 forehead right
    Offset(194.9, 276.6), // 3 brow center
    Offset(106.2, 304.2), // 4 temple left
    Offset(284.2, 304.2), // 5 temple right
    Offset(99.2, 368.9), // 6 cheek left
    Offset(290.9, 368.9), // 7 cheek right
    Offset(170.5, 391.6), // 8 nose left
    Offset(219.5, 391.6), // 9 nose right
    Offset(120.5, 433.9), // 10 jaw left
    Offset(269.2, 433.9), // 11 jaw right
    Offset(155.9, 475.6), // 12 chin left
    Offset(233.9, 475.6), // 13 chin right
    Offset(194.9, 493.2), // 14 chin
  ];

  /// نقطة في نص الجبهة (مش عليها دايرة) بتتقابل فيها الخطوط
  static const Offset _mid = Offset(194.9, 253.2);

  static const List<List<int>> _outline = [
    [0, 1], [1, 4], [4, 6], [6, 10], [10, 12], [12, 14],
    [14, 13], [13, 11], [11, 7], [7, 5], [5, 2], [2, 0],
    [1, 3], [2, 3], [6, 8], [7, 9],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final l in _outline) {
      canvas.drawLine(_pts[l[0]], _pts[l[1]], line);
    }
    // خطوط الجبهة: من الطرفين للنص، ومن فوق لتحت
    canvas.drawLine(_pts[1], _mid, line);
    canvas.drawLine(_mid, _pts[2], line);
    canvas.drawLine(_pts[0], _pts[3], line);

    final fill = Paint()..color = Colors.white;
    final ring = Paint()
      ..color = const Color(0xFF7C4DF0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1;

    for (final p in _pts) {
      canvas.drawCircle(p, 4.2, fill);
      canvas.drawCircle(p, 4.2, ring);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
