import 'package:flutter/material.dart';

import 'package:glow_skin/features/preferences/ui/onboarding/widgets/skin_progress_timeline.dart';

/// One line of "What is getting better?". It fades in when its week
/// (see [SkinProgressTimeline.sentenceWeeks]) is reached.
class ImprovementRow extends StatelessWidget {
  const ImprovementRow({
    super.key,
    required this.e,
    required this.vis,
    required this.sentence,
    required this.bg,
    required this.fg,
    required this.text,
  });

  /// Time in ms inside the loop.
  final double e;

  /// Global fade (in / out of the loop).
  final double vis;

  /// Index of the sentence (0..2).
  final int sentence;
  final Color bg;
  final Color fg;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = SkinProgressTimeline.reveal(e, sentence);

    return Opacity(
      opacity: t * vis,
      child: Transform.translate(
        offset: Offset(0, (1 - t) * 10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(Icons.check_rounded, size: 18, color: fg),
              ),
              const SizedBox(width: 14),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: SkinProgressColors.dark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
