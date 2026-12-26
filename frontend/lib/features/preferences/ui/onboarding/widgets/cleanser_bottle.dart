import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// زجاجة Gentle Cleanser (بيضاء بمضخة)
class CleanserBottle extends StatelessWidget {
  const CleanserBottle({super.key});

  static const double width = 78;
  static const double height = 140;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          CustomPaint(
            size: const Size(width, height),
            painter: _CleanserPainter(),
          ),
          Positioned(
            left: 9,
            right: 9,
            top: 76,
            height: 52,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE4D9F2)),
              ),
              padding: const EdgeInsets.all(4),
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
                        color: AppColors.logoSkin,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Gentle',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'Cleanser',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.logoSkin,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '150 ml · 5 fl oz',
                      style: TextStyle(fontSize: 4.5, color: Colors.black45),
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

class _CleanserPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cx = w / 2;

    // الجسم
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 46, w, size.height - 46),
      const Radius.circular(16),
    );
    canvas.drawRRect(
      body.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0xFF7C3AED).withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Colors.white, Color(0xFFEFEAF7), Colors.white],
        ).createShader(body.outerRect),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFFE4D9F2),
    );

    final metal = const LinearGradient(
      colors: [Color(0xFF9CA3AF), Color(0xFFF3F4F6), Color(0xFF9CA3AF)],
    );

    // الرقبة
    final collar = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 16, 32, 32, 16),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      collar,
      Paint()..shader = metal.createShader(collar.outerRect),
    );

    // عمود المضخة
    final stem = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 5, 12, 10, 22),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      stem,
      Paint()..shader = metal.createShader(stem.outerRect),
    );

    // رأس المضخة (بيمتد يمين)
    final head = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 12, 4, 40, 12),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      head,
      Paint()..shader = metal.createShader(head.outerRect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
