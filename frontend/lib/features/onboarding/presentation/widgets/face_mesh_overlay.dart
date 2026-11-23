import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Draws the face-scan mesh on top of the face image.
/// Uses the same transform as Image(fit: BoxFit.cover, alignment: topCenter),
/// so the points always sit on the same spots of the face.
class FaceMeshPainter extends CustomPainter {
  const FaceMeshPainter();

  static const _w = 390.0;
  static const _h = 570.0;

  static const List<Offset> _pts = [
    Offset(195, 226), // 0 top
    Offset(138, 253), // 1 forehead left
    Offset(252, 253), // 2 forehead right
    Offset(195, 276), // 3 brow center
    Offset(106, 303), // 4 temple left
    Offset(284, 303), // 5 temple right
    Offset(99, 369), // 6 cheek left
    Offset(291, 369), // 7 cheek right
    Offset(170, 391), // 8 nose left
    Offset(219, 391), // 9 nose right
    Offset(120, 433), // 10 jaw left
    Offset(268, 433), // 11 jaw right
    Offset(155, 475), // 12 chin left
    Offset(234, 475), // 13 chin right
    Offset(195, 493), // 14 chin
  ];

  static const List<List<int>> _lines = [
    [0, 1],
    [0, 2],
    [0, 3],
    [1, 2],
    [1, 3],
    [2, 3],
    [1, 4],
    [4, 6],
    [6, 10],
    [10, 12],
    [12, 14],
    [14, 13],
    [13, 11],
    [11, 7],
    [7, 5],
    [5, 2],
    [6, 8],
    [7, 9],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // BoxFit.cover + Alignment.topCenter
    final scale = math.max(size.width / _w, size.height / _h);
    final dx = (size.width - _w * scale) / 2;
    Offset p(int i) => Offset(_pts[i].dx * scale + dx, _pts[i].dy * scale);

    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final l in _lines) {
      canvas.drawLine(p(l[0]), p(l[1]), linePaint);
    }

    final fill = Paint()..color = Colors.white;
    final ring = Paint()
      ..color = const Color(0xFF7B3FE4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    final r = 5.5 * scale;
    for (var i = 0; i < _pts.length; i++) {
      canvas.drawCircle(p(i), r, fill);
      canvas.drawCircle(p(i), r, ring);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
