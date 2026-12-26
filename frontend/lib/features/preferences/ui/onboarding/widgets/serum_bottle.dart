import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// زجاجة Daily Care Serum (مرسومة بالكود)
class SerumBottle extends StatelessWidget {
  const SerumBottle({super.key});

  static const double width = 100;
  static const double height = 190;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          CustomPaint(
            size: const Size(width, height),
            painter: _SerumPainter(),
          ),
          // الـ label
          Positioned(
            left: 15,
            right: 15,
            top: 96,
            height: 72,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(5),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'DERMALSCAN',
                      style: TextStyle(
                        fontSize: 6,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                        color: AppColors.logoSkin,
                      ),
                    ),
                    SizedBox(height: 3),
                    Icon(
                      Icons.water_drop_outlined,
                      size: 11,
                      color: AppColors.logoSkin,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Daily Care',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'Serum',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.logoSkin,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '30 ml · 1 fl oz',
                      style: TextStyle(fontSize: 5, color: Colors.black45),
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

class _SerumPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cx = w / 2;

    // الجسم (زجاج بنفسجي: أغمق على الأطراف وأفتح في النص)
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 66, w, size.height - 66),
      const Radius.circular(36),
    );
    // ظل خفيف تحت الزجاجة
    canvas.drawRRect(
      body.shift(const Offset(0, 6)),
      Paint()
        ..color = const Color(0xFF6D28D9).withOpacity(0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFFB79CF7), Color(0xFF7C3AED)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(body.outerRect),
    );

    // لمعة عمودية على الجنب
    final highlight = RRect.fromRectAndRadius(
      const Rect.fromLTWH(12, 90, 7, 85),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      highlight,
      Paint()..color = Colors.white.withOpacity(0.35),
    );

    // الرقبة المعدنية
    final collar = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 27, 46, 54, 24),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      collar,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF9CA3AF), Color(0xFFF3F4F6), Color(0xFF9CA3AF)],
        ).createShader(collar.outerRect),
    );

    // القطّارة
    final bulb = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 17, 0, 34, 52),
      const Radius.circular(17),
    );
    canvas.drawRRect(
      bulb,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF3B1478), Color(0xFF6D28D9), Color(0xFF3B1478)],
        ).createShader(bulb.outerRect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
