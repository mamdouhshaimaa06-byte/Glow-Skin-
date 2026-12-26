import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

import 'package:glow_skin/features/preferences/ui/onboarding/widgets/check_in_stepper.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/glow_meter.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/improvement_row.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/skin_progress_timeline.dart';

/// White card "Your skin progress". It owns its looping animation:
/// Week 1 -> Week 6, and the sentences below appear with their week.
class SkinProgressCard extends StatefulWidget {
  const SkinProgressCard({super.key});

  @override
  State<SkinProgressCard> createState() => _SkinProgressCardState();
}

class _SkinProgressCardState extends State<SkinProgressCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: SkinProgressTimeline.totalMs),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final e = _c.value * SkinProgressTimeline.totalMs;
        final p = SkinProgressTimeline.progress(e);
        final vis = SkinProgressTimeline.visibility(e);

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F8B4CEF),
                blurRadius: 28,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'Your skin progress',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: SkinProgressColors.dark,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Opacity(
                opacity: vis,
                child: GlowMeter(e: e, p: p),
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rough skin',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.hint,
                    ),
                  ),
                  Text(
                    'Getting better →',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: SkinProgressColors.pink,
                    ),
                  ),
                  Text(
                    'Glowing skin',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: SkinProgressColors.pink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(
                height: 1,
                thickness: 1,
                color: SkinProgressColors.divider,
              ),
              const SizedBox(height: 16),
              const Text(
                'Your weekly check-ins',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: SkinProgressColors.dark,
                ),
              ),
              const SizedBox(height: 10),
              Opacity(
                opacity: vis,
                child: CheckInStepper(e: e, p: p),
              ),
              const SizedBox(height: 10),
              const Divider(
                height: 1,
                thickness: 1,
                color: SkinProgressColors.divider,
              ),
              const SizedBox(height: 16),
              const Text(
                'What is getting better?',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: SkinProgressColors.dark,
                ),
              ),
              const SizedBox(height: 10),
              ImprovementRow(
                e: e,
                vis: vis,
                sentence: 0,
                bg: SkinProgressColors.softPurple,
                fg: SkinProgressColors.purple,
                text: 'Fewer blackheads',
              ),
              ImprovementRow(
                e: e,
                vis: vis,
                sentence: 1,
                bg: SkinProgressColors.softPink,
                fg: SkinProgressColors.pink,
                text: 'Fewer breakouts',
              ),
              ImprovementRow(
                e: e,
                vis: vis,
                sentence: 2,
                bg: SkinProgressColors.softPurple,
                fg: SkinProgressColors.purple,
                text: 'Lighter dark spots',
              ),
            ],
          ),
        );
      },
    );
  }
}
