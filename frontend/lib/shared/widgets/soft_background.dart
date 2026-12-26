import 'package:flutter/material.dart';

/// خلفية الرئيسية ونتيجة التحليل زي Figma (ثابتة، مش بتتقلب مع اللغة):
/// تدرّج طولي + توهج بنفسجي فوق شمال + توهج وردي تحت يمين.
class SoftBackground extends StatelessWidget {
  const SoftBackground({super.key, required this.child});

  final Widget child;

  static RadialGradient _glow(Alignment c, Color color, double r) => RadialGradient(
        center: c,
        radius: r,
        colors: [color, color.withValues(alpha: 0)],
      );

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE7D6F8), Color(0xFFFCEFFF), Color(0xFFF8E2EE)],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: _glow(const Alignment(-0.76, -0.88), const Color(0xFFDCC4F6), 0.51),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: _glow(const Alignment(0.9, 0.63), const Color(0xFFF5CEE5), 0.56),
          ),
        ),
        child,
      ],
    );
  }
}
