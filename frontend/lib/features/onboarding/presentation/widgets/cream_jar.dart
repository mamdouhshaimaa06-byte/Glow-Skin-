import 'package:flutter/material.dart';

/// برطمان Restore Cream
class CreamJar extends StatelessWidget {
  const CreamJar({super.key});

  static const double width = 92;
  static const double height = 80;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          CustomPaint(size: const Size(width, height), painter: _JarPainter()),
          Positioned(
            left: 12,
            right: 12,
            top: 40,
            height: 32,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF3B1478),
                borderRadius: BorderRadius.circular(4),
              ),
              padding: const EdgeInsets.all(3),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'DERMALSCAN',
                      style: TextStyle(
                        fontSize: 5,
                        letterSpacing: 0.6,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Restore Cream',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;

    // الجسم
    final body = RRect.fromRectAndCorners(
      Rect.fromLTWH(3, 24, w - 6, size.height - 24),
      topLeft: const Radius.circular(4),
      topRight: const Radius.circular(4),
      bottomLeft: const Radius.circular(16),
      bottomRight: const Radius.circular(16),
    );
    canvas.drawRRect(
      body.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0xFF6D28D9).withOpacity(0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF5B21B6), Color(0xFF8B5CF6), Color(0xFF5B21B6)],
        ).createShader(body.outerRect),
    );

    // الغطاء المعدني
    final lid = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, 28),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      lid,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF9CA3AF), Color(0xFFF3F4F6), Color(0xFF9CA3AF)],
        ).createShader(lid.outerRect),
    );
    // خط ظل تحت الغطاء
    canvas.drawRect(
      Rect.fromLTWH(6, 26, w - 12, 2),
      Paint()..color = Colors.black.withOpacity(0.12),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
