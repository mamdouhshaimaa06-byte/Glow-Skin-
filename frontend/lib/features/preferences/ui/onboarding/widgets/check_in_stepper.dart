import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

import 'package:glow_skin/features/preferences/ui/onboarding/widgets/skin_progress_timeline.dart';

class CheckInStepper extends StatelessWidget {
  const CheckInStepper({super.key, required this.e, required this.p});

  final double e;
  final double p;

  @override
  Widget build(BuildContext context) {
    const purple = AppColors.brandPurple; // 👈 من AppColors
    const pink = AppColors.brandPink; // 👈 من AppColors

    return SizedBox(
      height: 54,
      child: LayoutBuilder(
        builder: (context, c) {
          final cell = c.maxWidth / 6;
          double cx(int i) => cell * (i + .5);
          final x0 = cx(0);
          final x5 = cx(5);
          final lineW = x5 - x0;
          final haloX = x0 + lineW * p / 5;
          final started = e >= SkinProgressTimeline.arrival(0);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: x0,
                top: 18,
                width: lineW,
                height: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.dotOff, // 👈 من AppColors
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Positioned(
                left: x0,
                top: 18,
                width: lineW,
                height: 4,
                child: ClipRect(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: p / 5,
                    child: Container(
                      width: lineW,
                      height: 4,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [purple, pink]),
                      ),
                    ),
                  ),
                ),
              ),
              if (started)
                Positioned(
                  left: haloX - 16,
                  top: 4,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: pink.withValues(alpha: .18), // 👈 withValues
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              for (var i = 0; i < 6; i++)
                Positioned(
                  left: cx(i) - 10,
                  top: 10,
                  child: Transform.scale(
                    scale: SkinProgressTimeline.pop(e, i),
                    child: _Dot(
                      active: e >= SkinProgressTimeline.arrival(i),
                      color: Color.lerp(purple, pink, i / 5)!,
                    ),
                  ),
                ),
              for (var i = 0; i < 6; i++)
                Positioned(
                  left: cx(i) - cell / 2,
                  width: cell,
                  top: 34,
                  child: Text(
                    'Week ${i + 1}',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: i == 5 ? FontWeight.w800 : FontWeight.w600,
                      color: e >= SkinProgressTimeline.arrival(i)
                          ? (i == 5 ? pink : AppColors.labelPurple)
                          : AppColors.labelOff, // 👈 من AppColors
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active, required this.color});

  final bool active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: active ? color : AppColors.dotOff, // 👈 من AppColors
        shape: BoxShape.circle,
      ),
      child: active
          ? const Icon(
              Icons.check_rounded,
              size: 13,
              color: AppColors.surface,
            ) // 👈 من AppColors
          : null,
    );
  }
}
