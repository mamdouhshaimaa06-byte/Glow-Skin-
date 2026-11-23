import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated girl taking a selfie: the right hand lifts the phone, the shutter
/// flashes, then the phone goes back down. The left hand keeps waving.
class ScanAvatar extends StatefulWidget {
  const ScanAvatar({super.key, this.size = 112});

  final double size;

  @override
  State<ScanAvatar> createState() => _ScanAvatarState();
}

class _ScanAvatarState extends State<ScanAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(painter: _AvatarPainter(_c.value)),
        ),
      ),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  _AvatarPainter(this.t);

  final double t; // 0..1 loop

  static const _skin = Color(0xFFFBD5C0);
  static const _hair = Color(0xFF2D1B4E);
  static const _purple = Color(0xFF8B4CEF);
  static const _pink = Color(0xFFED4880);

  double _ramp(double a, double b) {
    final x = ((t - a) / (b - a)).clamp(0.0, 1.0);
    return Curves.easeInOut.transform(x);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 100, 100),
        const Radius.circular(24),
      ),
    );

    // phases
    final up = _ramp(.08, .3) - _ramp(.72, .95); // phone raised: 0..1..0
    final flash = math.max(0.0, 1 - ((t - .46).abs() / .05)); // shutter flash

    // background
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 100),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDCC4F6), Color(0xFFF5CEE5)],
        ).createShader(const Rect.fromLTWH(0, 0, 100, 100)),
    );

    // scan brackets (pulse, grow on flash)
    final pulse = 1 + .04 * math.sin(t * 2 * math.pi * 3) + .07 * flash;
    canvas.save();
    canvas.translate(50, 50);
    canvas.scale(pulse);
    canvas.translate(-50, -50);
    final br = Paint()
      ..color = _pink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void corner(double x, double y, double dx, double dy) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y + dy * 14)
          ..lineTo(x, y)
          ..lineTo(x + dx * 14, y),
        br,
      );
    }

    corner(8, 8, 1, 1);
    corner(92, 8, -1, 1);
    corner(8, 92, 1, -1);
    corner(92, 92, -1, -1);
    canvas.restore();

    // shoulders
    canvas.drawPath(
      Path()
        ..moveTo(12, 100)
        ..quadraticBezierTo(12, 76, 50, 74)
        ..quadraticBezierTo(88, 76, 88, 100)
        ..close(),
      Paint()..color = Colors.white,
    );

    // neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(44, 64, 12, 14),
        const Radius.circular(4),
      ),
      Paint()..color = _skin,
    );

    // hair back + bun
    canvas.drawCircle(const Offset(50, 23), 8, Paint()..color = _hair);
    canvas.drawCircle(const Offset(50, 44), 20, Paint()..color = _hair);

    // face
    canvas.drawCircle(const Offset(50, 52), 17, Paint()..color = _skin);

    // fringe
    canvas.drawPath(
      Path()
        ..moveTo(33, 50)
        ..quadraticBezierTo(34, 34, 50, 34)
        ..quadraticBezierTo(66, 34, 67, 50)
        ..quadraticBezierTo(60, 42, 50, 42)
        ..quadraticBezierTo(40, 42, 33, 50)
        ..close(),
      Paint()..color = _hair,
    );

    // eyes, cheeks, smile
    final eye = Paint()..color = _hair;
    canvas.drawCircle(const Offset(44, 54), 1.7, eye);
    canvas.drawCircle(const Offset(56, 54), 1.7, eye);
    final cheek = Paint()..color = _pink.withOpacity(.25);
    canvas.drawCircle(const Offset(39, 59), 3.2, cheek);
    canvas.drawCircle(const Offset(61, 59), 3.2, cheek);
    canvas.drawPath(
      Path()
        ..moveTo(45.5, 59.5)
        ..quadraticBezierTo(50, 64, 54.5, 59.5),
      Paint()
        ..color = const Color(0xFFC2456B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    // left arm: waving hand
    final wave = math.sin(t * 2 * math.pi * 3);
    final leftHand = Offset(14 + 3 * wave, 66 - 1.5 * wave.abs());
    final sleeve = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(22, 92), leftHand, sleeve);
    canvas.drawCircle(leftHand, 4.6, Paint()..color = _skin);

    // right arm + phone
    final center = Offset.lerp(const Offset(80, 68), const Offset(76, 50), up)!;
    final angle = lerpDouble2(.1, -.2, up);
    final scale = lerpDouble2(1, 1.08, up);
    final handOffset =
        Offset(-9 * math.sin(angle), 9 * math.cos(angle)) * scale;
    canvas.drawLine(const Offset(82, 92), center + handOffset, sleeve);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.scale(scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7.5, -13, 15, 26),
        const Radius.circular(4),
      ),
      Paint()..color = _purple,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-6, -11.5, 12, 23),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFA77BF5),
    );
    canvas.drawCircle(
      const Offset(0, -8.5),
      2.2,
      Paint()..color = Colors.white.withOpacity(.9),
    );
    if (flash > 0) {
      canvas.drawCircle(
        const Offset(0, -8.5),
        3 + 6 * flash,
        Paint()..color = Colors.white.withOpacity(.7 * flash),
      );
    }
    canvas.restore();
    canvas.drawCircle(center + handOffset, 4.4 * scale, Paint()..color = _skin);

    // shutter flash overlay
    if (flash > 0) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 100, 100),
        Paint()..color = Colors.white.withOpacity(.6 * flash),
      );
    }

    // sparkle (bigger when the photo is taken)
    final r = 5 + 5 * flash + .8 * math.sin(t * 2 * math.pi * 2);
    final star = Path();
    for (var i = 0; i < 8; i++) {
      final a = -math.pi / 2 + i * math.pi / 4;
      final rad = i.isEven ? r : r * .3;
      final p = Offset(80 + rad * math.cos(a), 17 + rad * math.sin(a));
      if (i == 0) {
        star.moveTo(p.dx, p.dy);
      } else {
        star.lineTo(p.dx, p.dy);
      }
    }
    star.close();
    canvas.drawPath(star, Paint()..color = _pink);

    canvas.restore();
  }

  double lerpDouble2(double a, double b, double x) => a + (b - a) * x;

  @override
  bool shouldRepaint(covariant _AvatarPainter old) => old.t != t;
}
