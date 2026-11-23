import 'dart:math' as math;
import 'package:flutter/material.dart';

/// ألوان خاصة بصفحة الـ onboarding 3 (استبدلها بـ AppColors عندك لو عايز)
class P3Colors {
  P3Colors._();
  static const bg1 = Color(0xFFE0C9F6);
  static const bg2 = Color(0xFFF6E8F6);
  static const bg3 = Color(0xFFF3D2E8);
  static const purple = Color(0xFF9A5CEB);
  static const magenta = Color(0xFFC058C4);
  static const coral = Color(0xFFF0697F);
  static const pink = Color(0xFFF5578B);
  static const title = Color(0xFF14102B);
  static const body = Color(0xFF7D7390);
  static const accent = Color(0xFFA861A8);
}

class SerumShowcaseCard extends StatefulWidget {
  const SerumShowcaseCard({super.key});

  @override
  State<SerumShowcaseCard> createState() => _SerumShowcaseCardState();
}

class _SerumShowcaseCardState extends State<SerumShowcaseCard>
    with SingleTickerProviderStateMixin {
  // مدة الدورة الكاملة للحركة (قللها لو عايزها أسرع)
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 290,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(.75),
            const Color(0xFFF1E3F7).withOpacity(.55),
            Colors.white.withOpacity(.45),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(.8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: P3Colors.purple.withOpacity(.12),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // الدواير + الزجاجة (متحركة)
            Positioned.fill(child: CustomPaint(painter: _SerumPainter(_ctrl))),
            // الليبل
            Positioned(top: 112, child: _label()),

            // البادجات والشيب (بتتهز)
            Positioned(
              right: 20,
              top: 72,
              child: _Floating(
                anim: _ctrl,
                phase: 0,
                child: const _Badge(icon: Icons.check_rounded),
              ),
            ),
            Positioned(
              left: 22,
              top: 168,
              child: _Floating(
                anim: _ctrl,
                phase: 2.1,
                // درع وجواه علامة صح
                child: const _Badge(icon: Icons.verified_user_outlined),
              ),
            ),
            Positioned(
              right: 14,
              bottom: 24,
              child: _Floating(
                anim: _ctrl,
                phase: 4.2,
                child: const _IngredientsChip(),
              ),
            ),

            // النجوم
            const Positioned(right: 24, top: 18, child: _Sparkle(size: 20)),
            const Positioned(left: 20, bottom: 18, child: _Sparkle(size: 14)),
            const Positioned(right: 36, top: 150, child: _Sparkle(size: 8)),
          ],
        ),
      ),
    );
  }

  Widget _label() {
    return Container(
      width: 88,
      height: 78,
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.12),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'DERMALSCAN',
              style: TextStyle(
                fontSize: 5.5,
                fontWeight: FontWeight.w800,
                color: P3Colors.purple,
                letterSpacing: .4,
              ),
            ),
            SizedBox(height: 2),
            Icon(Icons.water_drop_outlined, size: 9, color: P3Colors.purple),
            SizedBox(height: 2),
            Text(
              'Daily Care',
              style: TextStyle(
                fontSize: 9.5,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: P3Colors.title,
              ),
            ),
            Text(
              'Serum',
              style: TextStyle(
                fontSize: 9.5,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: P3Colors.purple,
              ),
            ),
            SizedBox(height: 2),
            Text(
              '30 ml · 1 fl oz',
              style: TextStyle(fontSize: 4.5, color: P3Colors.body),
            ),
          ],
        ),
      ),
    );
  }
}

/// بيخلي أي ويدجت تطفو وتتهز بحركة خفيفة.
/// [phase] بيخلي كل عنصر يتحرك في توقيت مختلف عن التاني.
class _Floating extends StatelessWidget {
  final Animation<double> anim;
  final double phase;
  final Widget child;

  const _Floating({
    required this.anim,
    required this.phase,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: anim,
      child: child,
      builder: (_, child) {
        final a = anim.value * 2 * math.pi + phase;
        final dy = math.sin(a) * 5; // فوق وتحت
        final dx = math.cos(a * .8) * 2.5; // يمين وشمال
        final rot = math.sin(a * 1.3) * 0.06; // ميلان بسيط
        return Transform.translate(
          offset: Offset(dx, dy),
          child: Transform.rotate(angle: rot, child: child),
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  const _Badge({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(.9),
        boxShadow: [
          BoxShadow(
            color: P3Colors.purple.withOpacity(.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: 20, color: P3Colors.magenta),
    );
  }
}

class _IngredientsChip extends StatelessWidget {
  const _IngredientsChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.92),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: P3Colors.purple.withOpacity(.15),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.water_drop_outlined, size: 16, color: P3Colors.magenta),
          SizedBox(width: 8),
          Text(
            'Ingredients',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: P3Colors.title,
            ),
          ),
        ],
      ),
    );
  }
}

class _Sparkle extends StatelessWidget {
  final double size;
  const _Sparkle({required this.size});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SparklePainter());
}

class _SparklePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final s = size.width / 2;
    final p = Path()
      ..moveTo(c.dx, c.dy - s)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + s, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + s)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - s, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - s)
      ..close();
    canvas.drawPath(p, Paint()..color = P3Colors.magenta);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// بيرسم الدواير (متحركة) + الزجاجة (بصلة، كولار، رقبة، جسم، قاعدة)
class _SerumPainter extends CustomPainter {
  final Animation<double> anim;
  _SerumPainter(this.anim) : super(repaint: anim);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final t = anim.value; // 0..1
    final wave = math.sin(t * 2 * math.pi); // -1..1
    final wave2 = math.sin(t * 4 * math.pi + 1); // أسرع مرتين

    final ringC = Offset(cx, 150);

    // دايرة وردي رئيسية بتنبض
    canvas.drawCircle(
      ringC,
      90 + wave * 3,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = P3Colors.pink.withOpacity(.45 + .12 * wave),
    );

    // دايرة "صدى" خفيفة وراها
    canvas.drawCircle(
      ringC,
      100 + wave2 * 5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = P3Colors.pink.withOpacity(.12 + .08 * wave2),
    );

    // دايرة منقطة بتتنفس + لمعان بيلف حواليها
    for (var i = 0; i < 60; i++) {
      final a = i * 2 * math.pi / 60;
      final shimmer = (math.sin(a * 2 - t * 2 * math.pi) + 1) / 2; // 0..1
      canvas.drawCircle(
        ringC + Offset.fromDirection(a, 66 + wave2 * 2),
        0.8 + 0.7 * shimmer,
        Paint()..color = P3Colors.purple.withOpacity(.15 + .45 * shimmer),
      );
    }

    // خط منقط للـ chip
    final dash = Paint()
      ..color = P3Colors.purple.withOpacity(.3)
      ..strokeWidth = 1;
    _dashed(
      canvas,
      Offset(cx + 55, 175),
      Offset(size.width - 70, size.height - 40),
      dash,
    );
    _dashed(canvas, Offset(cx + 40, 110), Offset(size.width - 40, 90), dash);

    // القاعدة (platform)
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, 224), width: 170, height: 26),
      Paint()..color = Colors.white.withOpacity(.95),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, 228), width: 130, height: 16),
      Paint()
        ..color = P3Colors.purple.withOpacity(.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // جسم الزجاجة
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, 150), width: 100, height: 138),
      const Radius.circular(24),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFF6C3FD0),
            Color(0xFF9A6CF0),
            Color(0xFF7C4DDB),
            Color(0xFF5A32B8),
          ],
          stops: [0, .35, .7, 1],
        ).createShader(body.outerRect),
    );

    // لمعة
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 40, 98, 8, 100),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.white.withOpacity(.25),
    );

    // شعاع الضوء
    final beam = Rect.fromLTWH(cx - 12, 40, 24, 110);
    canvas.drawRect(
      beam,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withOpacity(.0), Colors.white.withOpacity(.55)],
        ).createShader(beam),
    );

    // الرقبة
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, 72), width: 42, height: 18),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF7447D6),
    );

    // الكولار (فضي)
    final collar = Rect.fromCenter(
      center: Offset(cx, 58),
      width: 58,
      height: 20,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(collar, const Radius.circular(4)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFB9B5C6), Color(0xFFF2F0F7), Color(0xFF9F9BB0)],
        ).createShader(collar),
    );

    // البصلة
    final bulb = RRect.fromRectAndCorners(
      Rect.fromCenter(center: Offset(cx, 28), width: 36, height: 46),
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: const Radius.circular(4),
      bottomRight: const Radius.circular(4),
    );
    canvas.drawRRect(
      bulb,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF1F1A5E), Color(0xFF3B2FA0), Color(0xFF1A154F)],
        ).createShader(bulb.outerRect),
    );
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 3.0, gap = 4.0;
    final total = (b - a).distance;
    final dir = (b - a) / total;
    for (double d = 0; d < total; d += dash + gap) {
      canvas.drawLine(a + dir * d, a + dir * math.min(d + dash, total), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SerumPainter old) => old.anim != anim;
}
