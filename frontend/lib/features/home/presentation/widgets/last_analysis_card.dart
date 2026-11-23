import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈
import 'package:glow_skin/core/localization/app_strings.dart';
import '../../domain/entities/last_analysis.dart';
import 'home_glass_panel.dart';

String _skinKey(String s) {
  final v = s.toLowerCase();
  if (v.contains('oily')) return 'oily_skin';
  if (v.contains('dry')) return 'dry_skin';
  if (v.contains('comb')) return 'combination_skin';
  if (v.contains('sens')) return 'sensitive_skin';
  return 'normal_skin';
}

String _concernLabel(BuildContext context, String label) {
  const keys = {
    'acne': 'acne',
    'blackheads': 'blackheads',
    'dark spots': 'dark_spots',
    'dark_spots': 'dark_spots',
  };
  final k = keys[label.trim().toLowerCase()];
  return k == null ? label : context.tr(k);
}

class LastAnalysisCard extends StatelessWidget {
  const LastAnalysisCard({super.key, required this.analysis, this.onTap});

  final LastAnalysis analysis;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // 👇 استخدمنا AppColors بدل HomeColors
    final fills = [
      AppColors.homeCream, // بدل Color(0xFFFDE0E6)
      AppColors.bgPurpleSoft, // بدل Color(0xFFEBDDFB)
      AppColors.bgPinkSoft, // بدل Color(0xFFF6DDF1)
    ];
    final texts = [
      AppColors.brandPink, // بدل Color(0xFFE04566)
      AppColors.brandPurple, // بدل HomeColors.purple
      AppColors.homeOrchid, // بدل HomeColors.orchid
    ];

    return GestureDetector(
      onTap: onTap,
      child: HomeGlassPanel(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    analysis.date,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: AppColors.homeSlate, // 👈
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr(_skinKey(analysis.skinType)),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.homeInk, // 👈
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < analysis.concerns.length; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: fills[i % fills.length],
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${_concernLabel(context, analysis.concerns[i].label)} '
                            '${analysis.concerns[i].percent}%',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: texts[i % texts.length],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _ScoreRing(score: analysis.score),
          ],
        ),
      ),
    );
  }
}

class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => SizedBox(
        width: 62,
        height: 62,
        child: CustomPaint(
          painter: _RingPainter(score / 100 * v),
          child: Center(
            child: Text(
              '${(score * v).round()}',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.homeInk, // 👈
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress);

  final double progress;

  static const _segments = 8;
  static const _gap = 0.32;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 6.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    const sweep = (math.pi * 2 - _segments * _gap) / _segments;

    final track = Paint()
      ..color = AppColors
          .bgPurpleSoft // 👈
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final fill = Paint()
      ..shader = const SweepGradient(
        colors: [
          AppColors.brandPurple, // 👈
          AppColors.brandPink, // 👈
          AppColors.brandPurple, // 👈
        ],
        transform: GradientRotation(-math.pi / 2),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < _segments; i++) {
      final start = -math.pi / 2 + i * (sweep + _gap) + _gap / 2;
      canvas.drawArc(rect, start, sweep, false, track);

      final part = (progress * _segments - i).clamp(0.0, 1.0);
      if (part > 0) {
        canvas.drawArc(rect, start, sweep * part, false, fill);
      }
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
