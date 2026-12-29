import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

enum CheckState { done, current, pending }

/// دايرة فحص واحدة في شاشة التحليل (نوع البشرة، حب الشباب، ...):
///   done    → حلقة خضرا + علامة صح
///   current → حلقة بتتملي (بنفسجي ← وردي) والاسم بنفسجي
///   pending → باهتة
class AnalysisCheckItem extends StatelessWidget {
  const AnalysisCheckItem({
    super.key,
    required this.asset,
    required this.label,
    required this.state,
    this.value = 0,
  });

  final String asset;
  final String label;
  final CheckState state;

  /// قد إيه الحلقة اتملت (للـ current بس)
  final double value;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: state == CheckState.pending ? 0.5 : 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 66,
            height: 66,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _RingPainter(state, value)),
                ),
                Center(
                  child: ClipOval(
                    child: Image.asset(
                      asset,
                      width: 54,
                      height: 54,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                if (state == CheckState.done)
                  Positioned(
                    left: -1,
                    top: 44,
                    child: Container(
                      width: 23,
                      height: 23,
                      decoration: BoxDecoration(
                        color: AppColors.scanStepDone,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 14,
                fontWeight: switch (state) {
                  CheckState.done => FontWeight.w700,
                  CheckState.current => FontWeight.w800,
                  CheckState.pending => FontWeight.w500,
                },
                color: switch (state) {
                  CheckState.done => AppColors.titleDark,
                  CheckState.current => AppColors.accentViolet,
                  CheckState.pending => AppColors.subtitleGrey,
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.state, this.value);

  final CheckState state;
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    switch (state) {
      case CheckState.done:
        canvas.drawCircle(
          c,
          size.width / 2 - 1.25,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = AppColors.scanStepDone,
        );
      case CheckState.pending:
        canvas.drawCircle(
          c,
          size.width / 2 - 1.25,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = AppColors.scanStepPending,
        );
      case CheckState.current:
        final r = size.width / 2 - 2;
        final rect = Rect.fromCircle(center: c, radius: r);
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = AppColors.scanProgressTrack,
        );
        canvas.drawArc(
          rect,
          -math.pi / 2,
          2 * math.pi * value.clamp(0.04, 1.0),
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.scanProgressStart, AppColors.scanProgressEnd],
            ).createShader(rect),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.state != state || old.value != value;
}
