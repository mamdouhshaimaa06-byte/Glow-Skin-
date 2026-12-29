import 'package:flutter/material.dart';
import 'package:glow_skin/features/skin_scan/logic/models/skin_analysis_result.dart';
import 'package:glow_skin/features/skin_scan/ui/widgets/concerns_card.dart';

/// العلامات اللي على صورة النتيجة (Figma: دواير صغيرة على الخدود والذقن).
/// بتتعرض لأكبر مشكلة بس، بلون مستواها. الأماكن ثابتة كنسبة من الصورة
/// (الموديل مش بيرجّع مكان المشكلة في الوش).
class ConcernMarkers extends StatelessWidget {
  const ConcernMarkers({super.key, required this.concern});

  final SkinConcern concern;

  /// (x, y, حجم الهالة) كنسبة من مساحة الصورة — من Figma
  static const _zones = <String, List<(double, double, double)>>{
    'acne': [
      (0.349, 0.646, 24),
      (0.357, 0.695, 20),
      (0.624, 0.671, 24),
      (0.683, 0.679, 20),
      (0.497, 0.816, 22),
    ],
    'blackheads': [(0.51, 0.62, 22), (0.46, 0.66, 18), (0.56, 0.66, 18)],
    'dark_spots': [(0.50, 0.43, 24), (0.40, 0.46, 18), (0.61, 0.46, 18)],
    'wrinkles': [(0.33, 0.56, 20), (0.69, 0.56, 20), (0.50, 0.42, 22)],
    'pores': [(0.45, 0.65, 20), (0.57, 0.65, 20), (0.50, 0.60, 18)],
  };

  @override
  Widget build(BuildContext context) {
    final points = _zones[concernKey(concern.name)];
    if (points == null) return const SizedBox.shrink();
    final color = levelOf(concern).color;

    return LayoutBuilder(
      builder: (context, c) => Stack(
        children: [
          for (final (x, y, s) in points)
            Positioned(
              left: x * c.maxWidth - s / 2,
              top: y * c.maxHeight - s / 2,
              child: _Marker(size: s, color: color),
            ),
        ],
      ),
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // هالة شفافة + حلقة بيضا + نقطة ملونة في النص
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.16),
      ),
      child: Container(
        width: size * 0.66,
        height: size * 0.66,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1),
          ),
        ),
      ),
    );
  }
}
